import SwiftUI
import SwiftData

// MARK: - App Entry Point
@main
struct EasyStrideApp: App {
    // MARK: Model Container Initialization
    private var modelContainer: ModelContainer = {
        do {
            return try MigrationManager.createModelContainer()
        } catch {
            fatalError("Failed to initialize ModelContainer: \(error)")
        }
    }()
    
    @State private var isAppLaunchScreenAnimationLoading = true
    @State private var alert: AppAlert?
    private let migrationManager = MigrationManager()
    @State private var settingsViewModel = SettingViewModel()
    @State private var historyVModel = HistoryViewModel()
    @State private var mainVModel: MainViewModel = MainViewModel()
    @State private var addVModal: AddActivityModelView = AddActivityModelView()
    @AppStorage(AppConstants.UserDefault.AppStorage.hasSeenOnboarding) var showOnboarding: Bool = false
    @State private var testing = false
    
//    // ✅ Custom initializer
//    init() {
//        let container = try! MigrationManager.createModelContainer()
//        self.modelContainer = container
//        _mainVModel = State(initialValue: MainViewModel(modelContext: container.mainContext))
//    }
    
    var body: some Scene {
        WindowGroup {
            Group {
                if isAppLaunchScreenAnimationLoading {
                    LaunchScreenAnimationView(viewVisible: $isAppLaunchScreenAnimationLoading)
                    
                } else {
                    if showOnboarding {
                        MainView()
                            .environment(mainVModel)
                            .environment(historyVModel)
                            .environment(settingsViewModel) // Inject settings view model
                            .environment(addVModal)
                    } else {
                        OnboardingViewText(testing: $testing)
                    }
                }
            }
            .environment(\.modelContext, modelContainer.mainContext)
            .preferredColorScheme(settingsViewModel.backgroundColor())
            .onAppear {
//                performMigrations()
            }
            // Application lifecycle event handlers
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in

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
        Task(priority: .background) { @MainActor in
            await synchronizeData()
        }
    }


    // MARK: Main Synchronization Function
    @MainActor
    private func synchronizeData() async {
        let modelContext = modelContainer.mainContext
        
        // Fetch routines, reminders, and activity tasks sequentially
        let routines = await fetchRoutinesForToday(using: modelContext)
        let activityTasks = await fetchActivityTasksForToday(using: modelContext)
        let easyStride = await fetchEasyStrideModelForToday(using: modelContext)
        
        // Ensure modelContext is used safely inside the main actor context
        await withTaskGroup(of: Void.self) { group in
            group.addTask { @MainActor in
                synchronizeActivityTasks(routines: routines, activityTasks: activityTasks, modelContext: modelContext, weekStart: historyVModel.weekStart)
            }
        }
        
        mainVModel.dayStatus = easyStride.first
    }
}
