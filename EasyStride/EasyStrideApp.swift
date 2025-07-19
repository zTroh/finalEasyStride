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
    
    @Environment(\.scenePhase) private var scenePhase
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
                performMigrations()
            }
            .onChange(of: scenePhase) {_, newPhase in
                if newPhase == .active {
                    Task(priority: .background) {
                        print("🌅 App became active — starting background sync...EasyStrideApp")
                        let bgManager = BackgroundManger(modelContainer: modelContainer)
                        let easyStride = await fetchEasyStrideModelForToday(modelContext: modelContainer.mainContext)
                        await bgManager.synchronizeActivityTasks(weekStart: historyVModel.weekStart)
                        print(">>> Background sync completed.")
                        await MainActor.run {
                            mainVModel.dayStatus = easyStride.first
                        }
                    }
                }
            }
            // Application lifecycle event handlers
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in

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
}
