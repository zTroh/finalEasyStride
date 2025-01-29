
import SwiftUI
import SwiftData
enum TodayTasksViewState {
    case idle
    case showAlert
    case showRequiredText
    case showRoutineRequiredText
    case showRedoButton
}

/// A view to display today's tasks, divided into completed and incomplete sections based on the task type.
struct TodayTasksView: View {
    // MARK: - Properties
    
    @State private var addVModal = AddActivityModelView()
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Query(filter: EasyStride.currentPredicate()) private var currentDay: [EasyStride]
    /// All curent day activities
    @Query(filter: ActivityTaskModel.complatedActivity()) private var currentActivities: [ActivityTaskModel]
    @Query(filter: ActivityTaskModel.returnInComplatedActivityTaskModel()) private var inComplatedActivities: [ActivityTaskModel]
    @Environment(\.modelContext) private var modelContext: ModelContext
    
    
    
    @Environment(\.presentationMode) var presentationMode
    @State private var viewState: TodayTasksViewState = .idle
    
    @State private var addActivity = false
    @State private var showAlert = false
    @State private var showRequiredText = false
    @State private var showRoutineRequiredText = false
    @State private var showRCategorySheet = false
    @State private var showRedoButton = false
    @State private var timer:Timer?
    let passingEditActivity: ActivityTaskModel?
    // MARK: - Body
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                if !inComplatedActivities.isEmpty || !currentActivities.isEmpty {
                    List {
                        completedActivitiesSection
                        filteredIncompleteActivitiesSection
                    }
                    .listStyle(.grouped)
                } else {
                    ContentUnavailableView(AppConstants.AppMessage.noActivity,
                                           systemImage: AppConstants.IconNames.taskComplatedTask,
                                           description: Text("You don't have any \(addVModal.taskType == .today ? "" : addVModal.taskType == .reminder ? "reminders" : "routines") activities yet.")
                    )
                }
                // Integrate the RedoButtonView
                RedoButtonView(viewState: $viewState, timer: $timer) {
                    // Define what happens when the redo button is tapped
                    triggerVibration(for: .impactOccurred)
                    redoLastAction()
                }
            }
            .sheet(isPresented: $addActivity, onDismiss: {
                if addVModal.isEditing {
                    resetInputItem()
                }
            }, content: {
                NavigationStack {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack {
                            CreateNewTaskFieldView(addVModal: addVModal, showRequiredText: showRequiredText,showRoutineRequiredText: showRoutineRequiredText, modelContext: modelContext)
                            Divider()
                            SubmitButton(color: addVModal.color, isEditing: addVModal.isEditing, action: handleAddOrUpdateActivity)
                        }
                    }
                    .padding()
                }
                
                .presentationDetents([.medium, .large])
            })
            .alert(isPresented: Binding(get: { viewState == .showAlert }, set: { _ in viewState = .idle })) {
                           Alert(
                               title: Text(AppConstants.AlertUtility.invalidDate),
                               message: Text(AppConstants.AlertUtility.dataIsOrder),
                               dismissButton: .default(Text("OK"))
                           )
                       }
            .onAppear {
                if passingEditActivity != nil {
                    addVModal.isEditing = true
                    editActivity(passingEditActivity!)
                }
            }
            .onDisappear {
                resetInputItem()
            }
            .navigationTitle("Today Tasks")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    AddButton(createNewActivity: $addActivity)
                        .onAppear { addActivity = true }
                }
                ToolbarItem(placement: .topBarLeading) {
                    SubNavigationCloseButtonView(presentationMode: presentationMode)
                }
            }
        }
    }
    // MARK: - Redo Action
    
    /// Handles the redo logic for restoring the last action.
    private func redoLastAction() {
        withAnimation(.spring()) {
            if let activity = addVModal.redoActivity {
                activity.isDeleted = false
                if activity.taskType == .routine {
                    activity.routine?.isDeleted = false
                } else if activity.taskType == .reminder {
                    activity.reminder?.isDeleted = false
                }
                
                if mainVModel.dayStatus == nil {
                    createNewCurrentDay(with: activity.isComplete)
                } else {
                    mainVModel.dayStatus?.status = updateCurrentDayIfNeeded(with: activity.isComplete)
                }
                saveContext(modelContext: modelContext)
                dismissRedoButton()
            }
        }
    }
    
    private func showRedoButtonWithTimer() {
          viewState = .showRedoButton
          timer?.invalidate()
          timer = Timer.scheduledTimer(withTimeInterval: 5, repeats: false) { _ in
              withAnimation { dismissRedoButton() }
          }
      }
    
    /// Dismisses the redo button and clears redo-related state.
    private func dismissRedoButton() {
        viewState = .idle
        timer?.invalidate()
        addVModal.redoActivity = nil
        addVModal.redoActivityIndex = nil
    }
    // MARK: - Sections
    private var completedActivitiesSection: some View {
        Group {
            if !currentActivities.isEmpty {
                Section(header: HeaderTitleView(title: "Completed", bold: true)) {
                    ForEach(currentActivities) { activity in
                        ActivityCellView(activity: activity, modelContext: modelContext)
                            .swipeActions {
                                Button(role: .destructive) { withAnimation {
                                    triggerVibration(for: .impactOccurred)
                                    deleteActivity(activity)
                                }} label: {
                                    VStack(spacing: AppConstants.Spacing.small) {
                                        SettingSectionIconView(iconName: AppConstants.IconNames.trashCan)
                                        Image(systemName: "square.and.arrow.up")
                                        Text("Delete")
                                    }
                                }
                                Button {withAnimation{
                                    triggerVibration(for: .impactOccurred)
                                    editActivity(activity)} } label: { VStack(spacing: AppConstants.Spacing.small){
                                    SettingSectionIconView(iconName: AppConstants.IconNames.edit)
                                    Text("Edit")
                                }
                                }
                            }
                    }
                    
                }
            } else {
                ContentUnavailableView(AppConstants.AppMessage.completedActivities,
                                       systemImage: AppConstants.IconNames.taskComplatedTask,
                                       description: Text("You have not completed any of your \(addVModal.taskType == .today ? "" : addVModal.taskType == .reminder ? "reminders" : "routines") activities yet.")
                )
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
    
    private var filteredIncompleteActivitiesSection: some View {
        Group {
            if !inComplatedActivities.isEmpty {
                Section(header: HeaderTitleView(title: "Incomplete", bold: true)) {
                    ForEach(inComplatedActivities) { activity in
                        TodayActivityItemView(activity: activity, currentDay: currentDay.first)
                            .swipeActions {
                                Button(role: .destructive) { withAnimation {
                                    triggerVibration(for: .impactOccurred)
                                    deleteActivity(activity)
                                }} label: {
                                    VStack(spacing: AppConstants.Spacing.small) {
                                        SettingSectionIconView(iconName: AppConstants.IconNames.trashCan)
                                        Image(systemName: "square.and.arrow.up")
                                        Text("Delete")
                                    }
                                    
                                }
                                Button {withAnimation{
                                    triggerVibration(for: .impactOccurred)
                                    editActivity(activity)} } label: {
                                    VStack(spacing: AppConstants.Spacing.small){
                                        SettingSectionIconView(iconName: AppConstants.IconNames.edit)
                                        Text("Edit")
                                    }
                                }
                            }
                    }
                }
            } else if inComplatedActivities.isEmpty {
                // Show a message when all activities are completed.
                ContentUnavailableView(AppConstants.AppMessage.allActvitiesCompleted,
                                       systemImage: AppConstants.IconNames.taskAllComplatedTask,
                                       description: Text("Great job! You have completed all your \(addVModal.taskType == .today ? "" : addVModal.taskType == .reminder ? "reminders" : "routines") activities.")
                )
            } else {
                // Show a message when no incomplete activities exist.
                ContentUnavailableView(AppConstants.AppMessage.noIncompleteActivities,
                                       systemImage: AppConstants.IconNames.taskIncomplatedTask,
                                       description: Text(AppConstants.AppMessage.noIncompleteActivitiesdescription)
                )
            }
            
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
    
    private func handleAddOrUpdateActivity() {
        // Ensure the activity string is not empty
        guard !addVModal.activityString.isEmpty else {
            showRequiredText = true
            return
        }
        
        // Validate routine-specific requirements
        if addVModal.taskType == .routine, addVModal.selectedDays.isEmpty {
            showRequiredText = false
            showRoutineRequiredText = true
            return
        }
        
        // Check if the activity is being edited
        if addVModal.isEditing {
            handleEditActivity()
        } else {
            // Add a new activity based on the task type
            switch addVModal.taskType {
            case .reminder:
                addReminder()
            case .routine:
                addRoutine()
            case .today:
                addTodayActivity()
            }
        }
        
        // Reset input fields and state
        resetInputItem()
    }
    private func handleEditActivity() {
        editTodayActivity()
    }
    
    
    
    private func resetModalState() {
        addVModal.isEditing = false
        addVModal.editActivityID = nil
        addVModal.editRoutineID = nil
        addVModal.editReminderID = nil
        addVModal.activityString = ""
        showAlert = false
        addActivity = false
    }
    private func resetInputItem() {
        addVModal.activityString = ""
        addVModal.color = .white
        addVModal.selectedTime = Date()
        addVModal.selectedDate = Date()
        addVModal.selectedDays  = []
        addVModal.notes = ""
        showRoutineRequiredText = false
        resetModalState()
        addVModal.allSeletedCategories = []
    }
    
    // MARK: - Add or Update Reminder
    func addReminder() {
        guard !addVModal.activityString.isEmpty else { return }
        mainVModel.incrementLiveActivitySize()
        let newReminder = ReminderDataModel(
            id: UUID(),
            startDate: addVModal.selectedDate,
            time: addVModal.selectedTime,
            text: addVModal.activityString,
            status: .pending,
            colorHex: addVModal.color.toHex() ?? "#FFFFFF", icon: "", category: addVModal.allSeletedCategories,
            notes: addVModal.notes,
            recurrence: addVModal.selectedRepeatOption
        )
        newReminder.recurrenceDays = generateRecurrenceDays(from: newReminder)
        let newActivityTask = ActivityTaskModel(
            id: newReminder.id,
            name: addVModal.activityString,
            colorHex: addVModal.color.toHex() ?? "#FFFFFF",
            startTime: newReminder.startDate,
            complationTime: nil,
            daysOfWeek: nil,
            taskType: .reminder,
            notes: addVModal.notes,
            category: addVModal.allSeletedCategories
        )
        newActivityTask.reminder = newReminder

        modelContext.insert(newReminder)
        modelContext.insert(newActivityTask)
        updateDayStatusForCreatedReminderAndRoutine()
        saveContext(modelContext: modelContext)
    }
    
    private func updateDayStatusForCreatedReminderAndRoutine() {
        let startOfDay = Calendar.current.startOfDay(for: Date.now)
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
            // Include items with a date between the start and end of the current day.
        if (addVModal.selectedDate >= startOfDay && addVModal.selectedDate <= endOfDay) {
            mainVModel.incrementLiveActivitySize()
            if mainVModel.dayStatus != nil {
                if mainVModel.liveComplatedActivitySize > 0 {
                    mainVModel.dayStatus?.status = .neutral
                }
            }
        }
    }
    
    // MARK: - Add or Update Routine
    func addRoutine() {
        guard !addVModal.activityString.isEmpty else { return }
        mainVModel.incrementLiveActivitySize()
        let newRoutine =
        RoutineDataModel(id: UUID(), startDate: Date(), time: addVModal.selectedTime, statusString: "pending" , title: addVModal.activityString, selectedDays: addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ","), colorHex: addVModal.color.toHex() ?? "#FFFFFF", category: addVModal.allSeletedCategories, notes: addVModal.notes)
        
        let newActivityTask = ActivityTaskModel(
            id: newRoutine.id,
            name: addVModal.activityString,
            colorHex: addVModal.color.toHex() ?? "#FFFFFF",
            startTime: addVModal.selectedTime, // Current date
            complationTime: nil,
            daysOfWeek: addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ","),
            taskType: .routine,
            notes: addVModal.notes,
            category: addVModal.allSeletedCategories
        )
        newActivityTask.routine = newRoutine
        modelContext.insert(newActivityTask)
        modelContext.insert(newRoutine)
        let calendar = Calendar.current
        let currentWeekday = calendar.component(.weekday, from: Date()) // Get the current weekday as an integer
        let currentWeekdayString = "\(currentWeekday)" // Convert the weekday to a string

        // Check if the current weekday exists in the `daysOfWeek` string
        if let daysOfWeek = newActivityTask.daysOfWeek, daysOfWeek.contains(currentWeekdayString) {
            mainVModel.incrementLiveActivitySize()
            // Proceed only if `dayStatus` is not nil
            if let dayStatus = mainVModel.dayStatus {
                // Update the status to `.neutral` if there are completed activities
                if mainVModel.liveComplatedActivitySize > 0 {
                    dayStatus.status = .neutral
                }
            }
        }
        saveContext(modelContext: modelContext)
    }
    
    // MARK: - Add or Update Today Activity
    func addTodayActivity() {
        guard !addVModal.activityString.isEmpty else { return }
        let newActivity = ActivityTaskModel(id:  UUID(), name: addVModal.activityString, colorHex: addVModal.color.toHex() ?? "#FFFFFF", startTime:Date(), complationTime: Date(), taskType: .today,notes: addVModal.notes,isComplete: .complete,isCompleteString: CompletionStatus.complete.rawValue, category: addVModal.allSeletedCategories)
        if mainVModel.dayStatus == nil {
            createNewCurrentDay(with: .complete)
        } else {
            mainVModel.dayStatus?.status = updateCurrentDayIfNeeded(with: .complete)
        }
        modelContext.insert(newActivity)
        saveContext(modelContext: modelContext)
    }
    // MARK: - Delete Activity
    func deleteActivity(_ activity: ActivityTaskModel) {
        activity.isDeleted = true
        addVModal.redoActivity = activity
        
        if activity.taskType == .reminder {
            activity.reminder?.isDeleted = true
        } else if activity.taskType == .routine {
            activity.routine?.isDeleted = true
        }

        if mainVModel.dayStatus == nil {
            createNewCurrentDayDelete(with: activity.isComplete)
        } else {
            mainVModel.dayStatus?.status = updateCurrentDayIfNeededForDeletion(with: activity.isComplete)
        }

        // **🔹 Show Redo Button when deleting**
        viewState = .showRedoButton
        
        // Start auto-dismiss timer
        showRedoButtonWithTimer()
        
        saveContext(modelContext: modelContext)
    }
    /// Creates a new `EasyStride` instance for the current day with the given repeated activity.
    /// - Parameter repeated: The `RoutineDataModel` representing the repeated activity.
    private func createNewCurrentDay(with status: CompletionStatus) {
        // Get the current date
        let currentDate = Date()
        
        // Create a new `EasyStride` instance
        let newDay = EasyStride(
            date: currentDate,
            dayOfMonth: Calendar.current.component(.day, from: currentDate),
            status: updateCurrentDayIfNeeded(with: status),
            dateMarked: currentDate
        )
        // Insert the new `EasyStride` into the model context
        mainVModel.dayStatus = newDay
        modelContext.insert(newDay)
    }
    
    /// Creates a new `EasyStride` instance for the current day with the given repeated activity.
    /// - Parameter repeated: The `RoutineDataModel` representing the repeated activity.
    private func createNewCurrentDayDelete(with status: CompletionStatus) {
        // Get the current date
        let currentDate = Date()
        
        // Create a new `EasyStride` instance
        let newDay = EasyStride(
            date: currentDate,
            dayOfMonth: Calendar.current.component(.day, from: currentDate),
            status: updateCurrentDayIfNeededForDeletion(with: status),
            dateMarked: currentDate
        )
        // Insert the new `EasyStride` into the model context
        mainVModel.dayStatus = newDay
        modelContext.insert(newDay)
    }
    
    // MARK: - Edit Today Activity
    func editTodayActivity() {
        addVModal.redoActivity?.text = addVModal.activityString
        addVModal.redoActivity?.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
        addVModal.redoActivity?.complationTime = Date()
        addVModal.redoActivity?.startTime = addVModal.selectedTime
        addVModal.redoActivity?.category?.removeAll()
        addVModal.redoActivity?.category = addVModal.allSeletedCategories
        addVModal.redoActivity?.notes = addVModal.notes
        
        if let activity = addVModal.redoActivity {
            if activity.taskType == .routine {
                activity.daysOfWeek = addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
                activity.routine?.text = addVModal.activityString
                activity.routine?.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
                activity.routine?.time = addVModal.selectedTime
                activity.routine?.category?.removeAll()
                activity.routine?.category = addVModal.allSeletedCategories
                activity.routine?.notes = addVModal.notes
            } else if activity.taskType == .reminder {
                activity.reminder?.text = addVModal.activityString
                activity.reminder?.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
                activity.reminder?.startDate = addVModal.selectedDate
                activity.reminder?.time = addVModal.selectedTime
                activity.reminder?.category?.removeAll()
                activity.reminder?.category = addVModal.allSeletedCategories
                activity.reminder?.notes = addVModal.notes
            }
        }
        print( "No Data")
        saveContext(modelContext: modelContext)
    }
    
    
    // MARK: - Edit Activity
    func editActivity(_ activity: ActivityTaskModel) {
        addVModal.isEditing = true
        addActivity.toggle()
        addVModal.activityString = activity.text
        addVModal.color = Color(hex: activity.colorHex) ?? .gray
        addVModal.selectedTime = activity.startTime
        addVModal.editActivityID = activity.id
        addVModal.taskType = activity.taskType ?? .today
        addVModal.notes = activity.notes ?? ""
        addVModal.allSeletedCategories = activity.category ?? []
        if activity.taskType == .routine, let daysOfWeek = activity.daysOfWeek {
            addVModal.selectedDays = Set(DayOfWeek.from(strings: daysOfWeek))
        }
        if activity.taskType == .reminder{
            addVModal.selectedDate = activity.startTime
        }
        addVModal.redoActivity = activity
    }
    
    /// Updates the status of the current day based on the completion status of an activity.
    /// - Parameter status: The completion status of the activity, either `.complete`, `.pending`, or other.
    /// - Returns: The updated `Status` for the current day:
    ///   - `.checked`: All activities are complete.
    ///   - `.neutral`: Some activities are complete, but not all.
    ///   - `.none`: No activities are completed.
    private func updateCurrentDayIfNeeded(with status: CompletionStatus) -> Status {
        // Decrement the total number of live activities
        mainVModel.incrementLiveActivitySize()
        
        switch status {
        case .complete:
            // Decrement the count of completed activities
            mainVModel.incrementLiveComplatedActivitySize()
            
            // If all activities are complete and there are still live activities
            if mainVModel.isActivitiesCompleted() && mainVModel.liveComplatedActivitySize > 0 && mainVModel.liveActivitySize > 0 {
                return .checked
            }
            // If there are still some completed activities but not all
            else if mainVModel.liveComplatedActivitySize > 0 {
                return .neutral
            }
            // No completed or live activities remaining
            return .none
            
        case .pending:
            // Check if all activities are complete or there are no live activities
            if mainVModel.isActivitiesCompleted() && mainVModel.liveComplatedActivitySize > 0 && mainVModel.liveActivitySize > 0 {
                return .checked
            }
            // If there are no live or completed activities
            else if mainVModel.liveActivitySize == 0 && mainVModel.liveComplatedActivitySize == 0 {
                return .none
            }
            // If some activities are completed
            else if mainVModel.liveComplatedActivitySize > 0 {
                return .neutral
            }
            // Default fallback
            return .none
            
        default:
            // Default to `.none` if the status doesn't match known cases
            return .none
        }
    }
    
    /// Updates the status of the current day after an activity deletion.
    /// - Parameter status: The completion status of the activity being deleted.
    /// - Returns: The updated `Status` for the current day:
    ///   - `.checked`: All activities are complete.
    ///   - `.neutral`: Some activities are complete, but not all.
    ///   - `.none`: No activities remain or all are pending.
    private func updateCurrentDayIfNeededForDeletion(with status: CompletionStatus) -> Status {
        // Decrement the total number of live activities
        mainVModel.decrementLiveActivitySize()
        
        switch status {
        case .complete:
            // Decrement the count of completed activities
            mainVModel.decrementLiveComplatedActivitySize()
            
            // If all activities are complete and there are still live activities
            if mainVModel.isActivitiesCompleted() && mainVModel.liveComplatedActivitySize > 0 && mainVModel.liveActivitySize > 0 {
                return .checked
            }
            // If there are still some completed activities but not all
            else if mainVModel.liveComplatedActivitySize > 0 {
                return .neutral
            }
            // No completed or live activities remaining
            return .none
            
        case .pending:
            // Check if all activities are complete or there are no live activities
            if mainVModel.isActivitiesCompleted() && mainVModel.liveComplatedActivitySize > 0 && mainVModel.liveActivitySize > 0 {
                return .checked
            }
            // If there are no live or completed activities
            else if mainVModel.liveActivitySize == 0 && mainVModel.liveComplatedActivitySize == 0 {
                return .none
            }
            // If some activities are completed
            else if mainVModel.liveComplatedActivitySize > 0 {
                return .neutral
            }
            // Default fallback
            return .none
            
        default:
            // Default to `.none` if the status doesn't match known cases
            return .none
        }
    }
    // MARK: - Update Current Day
    private func updateCurrentDayAfterDeletion(with status: CompletionStatus) {
        mainVModel.dayStatus?.status = updateCurrentDayIfNeededForDeletion(with: status)
    }
}



fileprivate struct SubmitButton: View {
    let color: Color
    let isEditing: Bool
    let action: () -> Void
    var body: some View {
        Button {
            triggerVibration(for: .impactOccurred)
            action()
        } label: {
            HStack {
                SettingSectionIconView(iconName: AppConstants.IconNames.squareAndRrrow,color: getTextColor(for: color))
                MidStringView(title: isEditing ? "Update" : "Add", color: getTextColor(for: color))
            }
            .frame(maxWidth: .infinity)
        }
        .customButtonStyle(color: nil, backGroundColor: color)
    }
}

fileprivate struct AddButton: View {
    @Binding var createNewActivity: Bool
    var body: some View {
        Button {
            withAnimation {
                triggerVibration(for: .impactOccurred)
                createNewActivity.toggle()
            }
        } label: {
                SubHeaderTitleView(title: createNewActivity ?  "Cancel" : "Add")
        }
    }
}

/// Function to check if the first date is older than the second date
private func isDateOlder(_ firstDate: Date, than currentDate: Date) -> Bool {
    return firstDate < currentDate
}
#Preview {
    TodayTasksView(passingEditActivity: nil)
}



/*
 // MARK: - Function to get Complete Reminders
 func getCompleteReminders(from reminders: [ReminderDataModel]) -> [ReminderDataModel] {
 return reminders
 .filter { $0.status == .complete }
 .sorted { $0.status.rawValue < $1.status.rawValue } // Sort by name in ascending order
 }
 */
