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
            .preferredColorScheme(.light)
            .onAppear {
                print(">>> AppDelegate.applicationDidFinishLaunching() <<<\n")
                performMigrations()
            }
            // Application lifecycle event handlers
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in
                mainVModel.saveLiveComplatedActivitySize()
                mainVModel.saveLiveActivitySize()
                print("didEnterBackgroundNotification")
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                print("didBecomeActiveNotification MAIN VIEW")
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
        
        // Synchronize activity tasks with routines and reminders
        synchronizeActivityTasks(routines: routines, activityTasks: activityTasks, modelContext: modelContext)
        synchronizeActivityTasksWithReminders(reminders: reminders, activityTasks: activityTasks, modelContext: modelContext)
        mainVModel.dayStatus = easyStride.first
        
    }
}

/*
 Code for Displaying Today's Tasks
 
 
 import SwiftUI
 import SwiftData

 struct TodaysTasksView: View {
     @Query private var todaysTasks: [ActivityTaskModel]
     @Environment(\.modelContext) private var modelContext

     init() {
 Explanation
 Predicate for Today's Tasks:

 The Query fetches tasks for the current day only:
 
         let todayStart = Calendar.current.startOfDay(for: Date())
         let tomorrowStart = Calendar.current.date(byAdding: .day, value: 1, to: todayStart)!
         
         _todaysTasks = Query(filter: #Predicate<ActivityTaskModel> {
             !$0.isDeleted &&
             $0.startTime >= todayStart && $0.startTime < tomorrowStart
         })
     }

     var body: some View {
         NavigationView {
             VStack {
                 if todaysTasks.isEmpty {
                     // Message for no tasks today
                     Text("No tasks for today!")
                         .font(.headline)
                         .foregroundColor(.gray)
                         .padding()
                 } else {
                     // List of today's tasks
                     List {
                         ForEach(todaysTasks) { task in
                             HStack {
                                 VStack(alignment: .leading, spacing: 8) {
                                     Text(task.text)
                                         .font(.headline)
                                         .foregroundColor(.primary)
                                     if let notes = task.notes, !notes.isEmpty {
                                         Text(notes)
                                             .font(.subheadline)
                                             .foregroundColor(.secondary)
                                     }
                                 }
                                 Spacer()
                                 // Show completion status
                                 if task.status == .complete {
                                     Image(systemName: "checkmark.circle.fill")
                                         .foregroundColor(.green)
                                 } else {
                                     Image(systemName: "circle")
                                         .foregroundColor(.gray)
                                 }
                             }
                         }
                         .onDelete(perform: deleteTask) // Optional: Swipe to delete
                     }
                 }
             }
             .navigationTitle("Today's Tasks")
             .toolbar {
                 ToolbarItem(placement: .navigationBarTrailing) {
                     Button("Add Task") {
                         // Action to add a new task
                     }
                 }
             }
         }
     }

     // MARK: - Delete Task
     private func deleteTask(at offsets: IndexSet) {
         for index in offsets {
             let task = todaysTasks[index]
             task.isDeleted = true
         }
         do {
             try modelContext.save()
         } catch {
             print("Failed to delete task: \(error.localizedDescription)")
         }
     }
 }

 */
