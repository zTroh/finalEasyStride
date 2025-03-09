import SwiftUI
import SwiftData

// MARK: - App Entry Point
@main
struct EasyStrideApp: App {
    // MARK: Model Container Initialization
    private let modelContainer: ModelContainer = {
        do {
            return try MigrationManager.createModelContainer()
        } catch {
            fatalError("Failed to initialize ModelContainer: \(error)")
        }
    }()
    
    @State private var viewVisible = true
    private let migrationManager = MigrationManager()
    @State private var settingsViewModel = SettingViewModel()
    @State private var historyVModel = HistoryViewModel()
    @State var mainVModel: MainViewModel = MainViewModel()
    @AppStorage(AppConstants.UserDefault.AppStorage.hasSeenOnboarding) var hasSeenOnboarding: Bool = false
    @State private var testing = false
    
    var body: some Scene {
        WindowGroup {
            Group {
                if viewVisible {
                    LaunchScreenAnimationView(viewVisible: $viewVisible)
                } else {
                    if hasSeenOnboarding {
                        MainView()
                            .environment(mainVModel)
                            .environment(historyVModel)
                            .environment(settingsViewModel) // Inject settings view model
                    } else {
                        OnboardingView(testing: $testing)
                    }
                }
            }
            .environment(\.modelContext, modelContainer.mainContext)
            .preferredColorScheme(settingsViewModel.backgroundColor())
            .onAppear {
                print(">>> AppDelegate.applicationDidFinishLaunching() <<<\n")
                performMigrations()
            }
            // Application lifecycle event handlers
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in
                mainVModel.saveComplatedActivity()
                mainVModel.saveNumberOfActivity()
                print("............")
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                    synchronizeDataOnAppLaunch()
            }
        }
    }
    
    // MARK: Perform Migrations
    private func performMigrations() {
        let targetSchemaVersion = 2 // Update to latest version
        do {
            try migrationManager.performMigration(to: targetSchemaVersion, context: modelContainer.mainContext)
        } catch {
            print("Migration failed: \(error)")
        }
    }
    
    // MARK: Synchronize Data on App Launch
    private func synchronizeDataOnAppLaunch() {
        Task { @MainActor in
            await synchronizeData()
        }
    }
    
    // MARK: Main Synchronization Function
    @MainActor
    private func synchronizeData() async {
        let modelContext = modelContainer.mainContext
        
        // Fetch routines, reminders, and activity tasks sequentially
        let routines = await fetchRoutinesForToday(using: modelContext)
        let reminders = await fetchRemindersForToday(using: modelContext)
        let activityTasks = await fetchActivityTasksForToday(using: modelContext)
        let easyStride = await fetchEasyStrideModelForToday(using: modelContext)
        
        
        // Ensure modelContext is used safely inside the main actor context
        await withTaskGroup(of: Void.self) { group in
            group.addTask { @MainActor in
                synchronizeActivityTasks(routines: routines, activityTasks: activityTasks, modelContext: modelContext)
            }
            group.addTask { @MainActor in
                synchronizeActivityTasksWithReminders(reminders: reminders, modelContext: modelContext)
            }
        }
        
        // Fetch routine and reminders after synchronization is complete
        mainVModel.routineAndReminder = await fetchroutineAndRemindersForToday(using: modelContext)
        mainVModel.dayStatus = easyStride.first
    }
}
