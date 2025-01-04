import SwiftUI
import SwiftData

/// A view to display today's tasks, divided into completed and incomplete sections based on the task type.
struct TodayTasksView: View {
    // MARK: - Properties

    /// View model for managing the addition of activities.
    @State private var addVModal = AddActivityModelView()
    /// Access to the main view model for global state and actions.
    /// Access to the main view model for global state and actions.
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    /// Query for fetching reminders filtered by the current predicate.
    @Query(filter: ReminderDataModel.currentPredicate()) private var reminders: [ReminderDataModel]

    /// Query for fetching routines filtered by the current day's predicate.
    @Query(filter: RoutineDataModel.currentDayPredicate()) private var routines: [RoutineDataModel]

    /// Query for fetching the current day's EasyStride data.
    @Query(filter: EasyStride.currentPredicate()) private var currentDay: [EasyStride]

    /// Access to the SwiftData model context for saving and updating data.
    @Environment(\.modelContext) private var modelContext: ModelContext
    @Environment(\.presentationMode) var presentationMode // Access the environment variable for dismissing the view.
    @State private var addActivity = false
    // MARK: - Body
    var body: some View {
        NavigationStack{
        ZStack {
            // If there are pending/incomplete or completed activities, show the list view.
            if hasPendingActivities || hasCompletedActivities {
                List {
                    // Section for completed activities
                    completedActivitiesSection
                    
                    // Section for filtered incomplete activities
                    filteredIncompleteActivitiesSection
                }
                .listStyle(.grouped)
            } else {
                // If there are no activities at all, display a default "No Activities" message.
                ContentUnavailableView(
                    "No Activities",
                    systemImage: AppConstants.IconNames.taskComplatedTask,
                    description: Text("You don't have any \(addVModal.taskType == .today ? "" : addVModal.taskType == .reminder ? "reminders" : "routines") activities yet.")
                )
            }
        }
        .sheet(isPresented: $addActivity) {
            createNewActivityView()
                .presentationDetents([.medium, .large])
        }
        .navigationTitle(navigationTitle) // Set the navigation title dynamically based on the task type.
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) { // Toolbar button on the top-right corner.
                HStack {
                    AddButton(createNewActivity: $addActivity)
                        .onAppear {
                            addActivity = true
                        }
                }
            }
            ToolbarItem(placement: .topBarLeading) { // Toolbar button on the top-right corner.
                HStack {
                    SubNavigationCloseButtonView(presentationMode: presentationMode)
                }
            }
            
        }
    }
    }
    // Helper function for input view
    private func createNewActivityView() -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: AppConstants.Spacing.medium) {
              
                SelectActivityView(vModel: addVModal, title: $addVModal.activityString)
                    .padding(.top, AppConstants.Spacing.medium)
                if addVModal.taskType == .routine {
                    SelectDaysOfTheWeekView(selectedDays: $addVModal.selectedDays)
                    Divider()
                }
                SelectTimeView(startDate: $addVModal.selectedTime,color: addVModal.color)
                
                if addVModal.taskType == .reminder {
                    Divider()
                    SelectDateView(selectedDate: $addVModal.selectedDate,color: addVModal.color)
                }
                Divider()
                VStack(alignment: .leading) {
                    HStack {
                        SettingSectionIconView(iconName: AppConstants.IconNames.taskComplatedTask, color: addVModal.color)
                        MidStringView(title: "Task Type",color: addVModal.color)
                    }
                    TaskTypePickerView(selectedTaskType: $addVModal.taskType)
                }
                Divider()
                HStack {
                    ColorPicker(selection: $addVModal.color) {
                        HStack {
                            SettingSectionIconView(iconName: "paintbrush",color: addVModal.color)
                            MidStringView(title: "Color",color: addVModal.color)
                        }
                    }
                    SelectColorView(color: $addVModal.color)
                }
                Divider()
                AddTaskNoteView(color: addVModal.color, notes: $addVModal.notes)
                Divider()
                Button {
                    if addVModal.taskType == .reminder{
                        addOrUpdateReminder()
                    } else if addVModal.taskType == .routine {
                        addOrUpdateReActivity()
                    } else {
                        addOrUpdateToDayActivty()
                    }
                } label: {
                    HStack {
                        SettingSectionIconView(iconName: "square.and.arrow.down")
                        MidStringView(
                            title: "Add")
                    }
                    .frame(maxWidth: .infinity)
                }
                .customButtonStyle(color: addVModal.color, backGroundColor: Color.green)
                .safeAreaPadding(.bottom)
            }
            .padding()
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
                            .swipeActions {
                                
                                Button {
                                    withAnimation(.default) {
                                        deleteActivity(activity)
                                    }
                                } label: {
                                    HeaderIconView(iconName: AppConstants.IconNames.trashCan)
                                }
                                .tint(.red)
                                Button {
                                    
                                } label: {
                                    HeaderIconView(iconName: AppConstants.IconNames.edit)
                                }
                                .tint(.green)
                            }
                        
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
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
                            .swipeActions {
                                
                                Button {
                                    withAnimation(.default) {
                                        deleteReminder(reminder)
                                    }
                                } label: {
                                    HeaderIconView(iconName: AppConstants.IconNames.trashCan)
                                }
                                .tint(.red)
                                Button {
                                    
                                } label: {
                                    HeaderIconView(iconName: AppConstants.IconNames.edit)
                                }
                                .tint(.green)
                            }
                        case .routine(let routine):
                            RoutineCellView(
                                routine: routine,
                                currentDay: currentDay.first,
                                opacity: 9,
                                color: getTextColor(for: Color(hex: routine.colorHex) ?? .gray),
                                modelContext: modelContext
                            )
                            .swipeActions {
                                
                                Button {
                                    withAnimation(.default) {
                                        deleteRoutine(routine)
                                    }
                                } label: {
                                    HeaderIconView(iconName: AppConstants.IconNames.trashCan)
                                }
                                .tint(.red)
                                Button {
                                    
                                } label: {
                                    HeaderIconView(iconName: AppConstants.IconNames.edit)
                                }
                                .tint(.green)
                            }
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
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

    /// Deletes an activity from the current day and updates the related data.
    private func deleteActivity(_ activity: ActivityEmoji) {
        guard let currentDay = currentDay.first else { return }
        
        // Remove the activity from the current day's activities.
        currentDay.activities.removeAll { $0.id == activity.id }
        
        // Handle deletion based on task type.
        switch activity.taskType {
        case .reminder:
            if let reminderToDelete = reminders.first(where: { $0.id == activity.id }) {
                deleteReminder(reminderToDelete)
            }
        case .routine:
            if let routineToDelete = routines.first(where: { $0.id == activity.id }) {
                deleteRoutine(routineToDelete)
            }
        default:
            print("deleteActivity Unknown task type: \(activity.taskType ?? .today)")
        }
    }

    /// Edits an activity (placeholder for future implementation).
    private func editActivity(_ activity: ActivityEmoji) {
        // Implement editing logic if required.
    }

    /// Deletes a reminder and updates the current day's status.
    private func deleteReminder(_ reminder: ReminderDataModel) {
        reminder.isDeleted = true
        updateCurrentDayAfterDeletion(with: reminder.status)
        saveContext()
    }

    /// Edits a reminder (placeholder for future implementation).
    private func editReminder(_ reminder: ReminderDataModel) {
        // Implement editing logic if required.
    }

    /// Deletes a routine and updates the current day's status.
    private func deleteRoutine(_ routine: RoutineDataModel) {
        routine.isDeleted = true
        updateCurrentDayAfterDeletion(with: routine.status)
        saveContext()
    }

    /// Edits a routine (placeholder for future implementation).
    private func editRoutine(_ routine: RoutineDataModel) {
        // Implement editing logic if required.

    }

    /// Updates the current day's status after an activity is deleted.
    /// - Parameter status: The completion status of the deleted activity.
    private func updateCurrentDayAfterDeletion(with status: CompletionStatus) {
        guard let currentDay = currentDay.first else { return }

        // Update the current day's status based on the remaining activities.
        currentDay.status = updateCurrentDayIfNeeded(with: status)
    }

    /// Updates the current day's status based on the given status.
    /// - Parameter status: The completion status to evaluate.
    /// - Returns: The updated status for the current day.
    private func updateCurrentDayIfNeeded(with status: CompletionStatus) -> Status {
        mainVModel.decrementLiveActivitySize() // Decrement the activity count.

        switch status {
        case .complete:
            mainVModel.decrementLiveComplatedActivitySize()
            if mainVModel.isActivitiesCompleted() && mainVModel.liveComplatedActivitySize != 0 {
                return .checked
            } else if mainVModel.liveComplatedActivitySize > 0 {
                return .neutral
            }
            return .none
            
        case .pending:
            if mainVModel.isActivitiesCompleted() && mainVModel.liveComplatedActivitySize != 0 {
                return .checked
            } else if mainVModel.liveComplatedActivitySize > 0 {
                return .neutral
            }
            return .none
            
        case .xmardown:
            if mainVModel.isActivitiesCompleted() && mainVModel.liveComplatedActivitySize != 0 {
                return .checked
            } else if mainVModel.liveComplatedActivitySize > 0 {
                return .neutral
            } else if mainVModel.liveComplatedActivitySize == 0 {
                return .xmark
            }
            return .none
        }
    }
    func addOrUpdateReminder() {
            // new item
        if !addVModal.activityString.isEmpty  {
                mainVModel.incrementLiveActivitySize()
                let newReminder = ReminderDataModel(
                    id: UUID(), date: addVModal.selectedDate,
                    time: addVModal.selectedTime, text: addVModal.activityString,
                    status: .pending,
                    colorHex: addVModal.color.toHex() ?? "#FFFFFF",
                    isEmoji: false)
                modelContext.insert(newReminder)
            addVModal.activityString = ""
            
            saveContext()
            }
    }
    func addOrUpdateReActivity() {

        if !addVModal.activityString.isEmpty  {
            mainVModel.incrementLiveActivitySize()
    let newActivity = RoutineDataModel(id: UUID(), date: Date(), time: addVModal.selectedTime, status: .pending, title: addVModal.activityString, selectedDays: addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ","), colorHex: addVModal.color.toHex() ?? "#FFFFFF",isEmoji: false, isDeleted: false)
            modelContext.insert(newActivity)
        
    addVModal.activityString = ""
    
    saveContext()
        }
    }
    func addOrUpdateToDayActivty() {
       

        if !addVModal.activityString.isEmpty  {
            mainVModel.incrementLiveActivitySize()
            let actionActivity = ActivityEmoji(id: UUID(), name: addVModal.activityString, isSelected: false, colorHex: addVModal.color.toHex() ?? "#FFFFFF", startTime: addVModal.selectedDate, complationTime: Date(), taskType: .today)
            guard let currentDay = currentDay.first else {
                // Get the current date
                let currentDate = Date()
                // Create a new `EasyStride` instance
                let newDay = EasyStride(
                    date: currentDate,
                    dayOfMonth: Calendar.current.component(.day, from: currentDate),
                    status: Status.none,
                    dateMarked: currentDate
                )
                newDay.activities.append(actionActivity)
                modelContext.insert(newDay)
                addVModal.activityString = ""
                saveContext()
                return
            }
            currentDay.activities.append(actionActivity)
            addVModal.activityString = ""
            saveContext()
        }
    }


    /// Saves the current context, printing a success or failure message.
    private func saveContext() {
        do {
            try modelContext.save()
            print("Context saved successfully!")
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
        }
    }

    
    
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
fileprivate struct AddButton: View {
    @Binding var createNewActivity: Bool
    var body: some View {
        Button {
            withAnimation {
                createNewActivity.toggle()
            }
        } label: {
            if createNewActivity {
                SubHeaderTitleView(title:"Cancel")
            } else {
                SubHeaderIconView(iconName: "plus")
            }
            
            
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
