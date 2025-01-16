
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
            
            .onAppear {
                performMigrations()
            }
            // Application lifecycle event handlers
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in
                mainVModel.saveLiveComplatedActivitySize()
                mainVModel.saveLiveActivitySize()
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

