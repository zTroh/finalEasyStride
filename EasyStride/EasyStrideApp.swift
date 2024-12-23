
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
        }
    }

    // MARK: Perform Migrations
    private func performMigrations() {
        let targetSchemaVersion = 4 // Update to latest version
        do {
            try migrationManager.performMigration(to: targetSchemaVersion, context: modelContainer.mainContext)
        } catch {
            print("Migration failed: \(error)")
        }
    }
}

