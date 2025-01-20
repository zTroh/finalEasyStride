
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
                print(">>> AppDelegate.applicationDidFinishLaunching() <<<\n")
                performMigrations()
            }
            // Application lifecycle event handlers
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in
                mainVModel.saveLiveComplatedActivitySize()
                mainVModel.saveLiveActivitySize()
                print("didEnterBackgroundNotification")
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

//func initializeDailyActivities(for date: Date, context: ModelContext) {
//    let today = Calendar.current.startOfDay(for: date)
//    let currentWeekday = Calendar.current.component(.weekday, from: today)
//
//    let fetchDescriptor = FetchDescriptor<RoutineDataModel>(
//        predicate: #Predicate { routine in
//            routine.selectedDays.contains("\(currentWeekday)") && !routine.isDeleted
//        }
//    )
//    let routinesFetch = FetchDescriptor<RoutineDataModel>()
//    do {
//        let routines = try context.fetch(routinesFetch)
//        for routine in routines {
//            if !dailyActivityExists(for: routine, on: today, context: context) {
//                let newActivity =  RoutineDataModel(id: UUID(), startDate: today, time: Date(), statusString: "pending" , title: routine.text, selectedDays: routine.selectedDays, colorHex: routine.colorHex, category: routine.category, notes: routine.notes)
//                context.insert(newActivity)
//            }
//        }
//    } catch {
//        
//    }
//
//
////
////    // Fetch reminders for today
////    let reminders = context.fetch(ReminderDataModel.self).filter { !$0.isDeleted }
////    for reminder in reminders {
////        if !dailyActivityExists(for: reminder, on: today, context: context) {
////            let newActivity = DailyActivity(date: today, reminder: reminder)
////            context.insert(newActivity)
////        }
////    }
//}
//import SwiftData
//
//func dailyActivityExists(for routine: RoutineDataModel, on date: Date, context: ModelContext) -> Bool {
//    // Create a fetch descriptor with a predicate
//    let fetchDescriptor = FetchDescriptor<ActivityTaskModel>(
//        predicate: #Predicate { activity in
//            activity.id == routine.id && Calendar.current.isDate(activity.startTime, inSameDayAs: date)
//        }
//    )
//    
//    do {
//        // Fetch the matching activities
//        let activities = try context.fetch(fetchDescriptor)
//        return !activities.isEmpty // Return true if any matching activity exists
//    } catch {
//        print("Error fetching activities: \(error.localizedDescription)")
//        return false // Return false in case of an error
//    }
//}


//
//func dailyActivityExists(for reminder: ReminderDataModel, on date: Date, context: ModelContext) -> Bool {
//    return context.fetch(DailyActivity.self).contains { activity in
//        activity.reminder?.id == reminder.id && Calendar.current.isDate(activity.date, inSameDayAs: date)
//    }
//}
//func fetchDailyActivities(for date: Date, context: ModelContext) -> [DailyActivity] {
//    let today = Calendar.current.startOfDay(for: date)
//    return context.fetch(DailyActivity.self).filter { activity in
//        Calendar.current.isDate(activity.date, inSameDayAs: today)
//    }
//}
//func markActivityComplete(_ activity: DailyActivity, context: ModelContext) {
//    activity.isCompleted = true
//    try? context.save() // Save the context after marking as complete
//}
