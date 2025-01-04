import SwiftUI
import SwiftData

/// A view to display today's tasks, divided into completed and incomplete sections based on the task type.
struct TodayTasksView: View {
    // MARK: - Properties

    /// View model for managing the addition of activities.
    @State private var addVModal = AddActivityModelView()

    /// Query for fetching reminders filtered by the current predicate.
    @Query(filter: ReminderDataModel.currentPredicate()) private var reminders: [ReminderDataModel]

    /// Query for fetching routines filtered by the current day's predicate.
    @Query(filter: RoutineDataModel.currentDayPredicate()) private var routines: [RoutineDataModel]

    /// Query for fetching the current day's EasyStride data.
    @Query(filter: EasyStride.currentPredicate()) private var currentDay: [EasyStride]

    /// Access to the SwiftData model context for saving and updating data.
    @Environment(\.modelContext) private var modelContext: ModelContext
    @Environment(\.presentationMode) var presentationMode // Access the environment variable for dismissing the view.
    // MARK: - Body
    var body: some View {
        ZStack {
            // If there are pending/incomplete or completed activities, show the list view.
            if hasPendingActivities || hasCompletedActivities {
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(alignment: .leading) {
                        // Section for completed activities
                        completedActivitiesSection
                        
                        // Section for filtered incomplete activities
                        filteredIncompleteActivitiesSection
                    }
                }
            } else {
                // If there are no activities at all, display a default "No Activities" message.
                ContentUnavailableView(
                    "No Activities",
                    systemImage: AppConstants.IconNames.taskComplatedTask,
                    description: Text("You don't have any \(addVModal.taskType == .today ? "" : addVModal.taskType == .reminder ? "reminders" : "routines") activities yet.")
                )
            }
        }
        .padding(.horizontal)
        .navigationTitle(navigationTitle) // Set the navigation title dynamically based on the task type.
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) { // Toolbar button on the top-right corner.
                SubNavigationCloseButtonView(presentationMode: presentationMode)
            }
            
        }
    }

    // MARK: - Computed Properties

    /// Determines if there are any completed activities in the current day.
    private var hasCompletedActivities: Bool {
        currentDay.first?.activities.count ?? 0 > 0
    }

    /// Determines if there are any pending or xmardown activities for the selected task type.
    private var hasPendingActivities: Bool {
        !filteredIncompleteActivities.isEmpty
    }

    /// Dynamically sets the navigation title based on the selected task type.
    private var navigationTitle: String {
        switch addVModal.taskType {
        case .today:
            return "Today"
        case .routine:
            return "Routines"
        case .reminder:
            return "Reminders"
        }
    }

    /// Filters and returns incomplete activities based on the selected `TaskType`.
    private var filteredIncompleteActivities: [CombinedActivity] {
        switch addVModal.taskType {
        case .today:
            // Combine reminders and routines for "Today" tasks.
            return getPendingAndXmardownCombined(reminders: reminders, routines: routines)
        case .routine:
            // Filter only routines for "Routine" tasks.
            return routines
                .filter { $0.status == .pending || $0.status == .xmardown }
                .map { CombinedActivity.routine($0) }
        case .reminder:
            // Filter only reminders for "Reminder" tasks.
            return reminders
                .filter { $0.status == .pending || $0.status == .xmardown }
                .map { CombinedActivity.reminder($0) }
        }
    }

    // MARK: - Sections

    /// Displays the section for completed activities or a message if none exist.
    private var completedActivitiesSection: some View {
        Group {
            if let currentDay = currentDay.first, hasCompletedActivities {
                // Display completed activities when available.
                Section(header: HeaderTitleView(title: "Completed", bold: true).padding(.vertical, AppConstants.Padding.small)) {
                    ForEach(currentDay.activities) { activity in
                        ActivityCellView(
                            reminders: reminders,
                            routines: routines,
                            activity: activity,
                            modelContext: modelContext,
                            taskType: activity.taskType ?? .today,
                            currentDay: currentDay,
                            opacity: 9
                        )
                    }
                }
            } else {
                // Show a "No Completed Activities" message when none exist.
                ContentUnavailableView(
                    "Completed Activities",
                    systemImage: AppConstants.IconNames.taskComplatedTask,
                    description: Text("You have not completed any of your \(addVModal.taskType == .today ? "" : addVModal.taskType == .reminder ? "reminders" : "routines") activities yet.")
                )
            }
        }
    }

    /// Displays the section for filtered incomplete activities or a message if all activities are completed.
    private var filteredIncompleteActivitiesSection: some View {
        Group {
            if hasPendingActivities {
                // Display incomplete activities when available.
                Section(header: HeaderTitleView(title: "Incomplete", bold: true).padding(.vertical, AppConstants.Padding.small)) {
                    ForEach(filteredIncompleteActivities) { activity in
                        switch activity {
                        case .reminder(let reminder):
                            ReminderCellView(
                                reminder: reminder,
                                currentDay: currentDay.first,
                                opacity: 9,
                                color: getTextColor(for: Color(hex: reminder.colorHex) ?? .gray),
                                modelContext: modelContext
                            )
                        case .routine(let routine):
                            RoutineCellView(
                                routine: routine,
                                currentDay: currentDay.first,
                                opacity: 9,
                                color: getTextColor(for: Color(hex: routine.colorHex) ?? .gray),
                                modelContext: modelContext
                            )
                        }
                    }
                }
            } else if hasCompletedActivities {
                // Show a message when all activities are completed.
                ContentUnavailableView(
                    "All Activities Completed",
                    systemImage: AppConstants.IconNames.taskAllComplatedTask,
                    description: Text("Great job! You have completed all your \(addVModal.taskType == .today ? "" : addVModal.taskType == .reminder ? "reminders" : "routines") activities.")
                )
            } else {
                // Show a message when no incomplete activities exist.
                ContentUnavailableView(
                    "No Incomplete Activities",
                    systemImage: AppConstants.IconNames.taskIncomplatedTask,
                    description: Text("You don't have any incomplete activities.")
                )
            }
        }
    }

    // MARK: - Functions

    /// Retrieves combined pending and xmardown reminders and routines.
    func getPendingAndXmardownCombined(
        reminders: [ReminderDataModel],
        routines: [RoutineDataModel]
    ) -> [CombinedActivity] {
        let filteredReminders = reminders
            .filter { $0.status == .pending || $0.status == .xmardown }
            .map { CombinedActivity.reminder($0) }

        let filteredRoutines = routines
            .filter { $0.status == .pending || $0.status == .xmardown }
            .map { CombinedActivity.routine($0) }

        return (filteredReminders + filteredRoutines).shuffled() // Combine and shuffle the results.
    }
}

// MARK: - CombinedActivity Enum

/// Represents a combined activity, either a reminder or routine, for display in the UI.
enum CombinedActivity: Identifiable {
    case reminder(ReminderDataModel)
    case routine(RoutineDataModel)

    /// Unique identifier for each activity.
    var id: UUID {
        switch self {
        case .reminder(let reminder):
            return reminder.id
        case .routine(let routine):
            return routine.id
        }
    }
}

#Preview {
    TodayTasksView()
}



/*
 // MARK: - Function to get Complete Reminders
 func getCompleteReminders(from reminders: [ReminderDataModel]) -> [ReminderDataModel] {
     return reminders
         .filter { $0.status == .complete }
         .sorted { $0.status.rawValue < $1.status.rawValue } // Sort by name in ascending order
 }
 */
