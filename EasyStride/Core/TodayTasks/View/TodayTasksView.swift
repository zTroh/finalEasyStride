
import SwiftUI
import SwiftData

/// A view to display today's tasks, divided into completed and incomplete sections based on the task type.
struct TodayTasksView: View {
    // MARK: - Properties
    
    @State private var addVModal = AddActivityModelView()
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Query(filter: ReminderDataModel.currentPredicate()) private var reminders: [ReminderDataModel]
    @Query(filter: RoutineDataModel.currentDayPredicate()) private var routines: [RoutineDataModel]
    @Query(filter: EasyStride.currentPredicate()) private var currentDay: [EasyStride]
    /// All curent day activities
    @Query(filter: ActivityTaskModel.currentPredicate()) private var currentActivities: [ActivityTaskModel]
    @Environment(\.modelContext) private var modelContext: ModelContext
    
    @Environment(\.presentationMode) var presentationMode
    @State private var addActivity = false
    @State private var showAlert = false
    @State private var showRequiredText = false
    @State private var showRoutineRequiredText = false
    @State private var showRCategorySheet = false
    @State private var showRedoButton = false
    @State private var timer:Timer?
    // MARK: - Body
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                if hasPendingActivities || hasCompletedActivities {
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
                RedoButtonView(showRedoButton: $showRedoButton, timer: $timer) {
                    // Define what happens when the redo button is tapped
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
            .alert(isPresented: $showAlert) {
                Alert(
                    title: Text(AppConstants.AlertUtility.invalidDate),
                    message: Text(AppConstants.AlertUtility.dataIsOrder),
                    dismissButton: .default(Text("OK"))
                )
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
            if let routine = addVModal.redoRoutine {
                // Restore a deleted routine
                routine.isDeleted = false
            }
            if let activity = addVModal.redoActivity {
                if !currentActivities.contains(where: { $0.id == activity.id }) {
                    modelContext.insert(activity)
                }
            }

            if let reminder = addVModal.redoReminder {
                // Restore a deleted reminder
                reminder.isDeleted = false
            }
            // Save changes and dismiss the redo button
            saveContext()
            dismissRedoButton()
            
        }
    }
    
    private func showRedoButtonWithTimer() {
        showRedoButton = true
        
        // Invalidate any existing timer to prevent overlaps
        timer?.invalidate()
        
        // Use a closure that does not strongly capture `self`
        timer = Timer.scheduledTimer(withTimeInterval: 5, repeats: false) { [showRedoButton] _ in
            // Set `showRedoButton` to false safely
            if showRedoButton == true {
                withAnimation {
                    dismissRedoButton()
                }
            }
        }
    }
    
    
    /// Dismisses the redo button and clears redo-related state.
    private func dismissRedoButton() {
        // Hide the redo button
        showRedoButton = false
        
        // Invalidate the timer to prevent further executions
        timer?.invalidate()
        
        // Clear all redo-related data
        addVModal.redoRoutine = nil
        addVModal.redoActivity = nil
        addVModal.redoReminder = nil
        addVModal.redoActivityIndex = nil
    }
    
    // MARK: - Sections
    private var completedActivitiesSection: some View {
        Group {
            if hasCompletedActivities {
                Section(header: HeaderTitleView(title: "Completed", bold: true)) {
                    ForEach(currentActivities) { activity in
                        ActivityCellView(reminders: reminders, routines: routines, activity: activity, currentActivities: currentActivities, modelContext: modelContext, taskType: activity.taskType ?? .today, currentDay: currentDay.first, opacity: 9)
                            .swipeActions {
                                Button(role: .destructive) { withAnimation { deleteActivity(activity)
                                }} label: { Text("Delete")
                                }
                                Button {withAnimation{ editActivity(activity)} } label: { Text("Edit")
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
            if hasPendingActivities {
                Section(header: HeaderTitleView(title: "Incomplete", bold: true)) {
                    ForEach(filteredIncompleteActivities) { activity in
                        activityCell(for: activity)
                    }
                }
            } else if hasCompletedActivities {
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
    
    private func activityCell(for activity: CombinedActivity) -> some View {
        switch activity {
        case .reminder(let reminder):
            return AnyView(ReminderCellView(reminder: reminder, currentDay: currentDay.first, opacity: 9, color: getTextColor(for: Color(hex: reminder.colorHex) ?? .white), modelContext: modelContext, currentActivities: currentActivities)
                .swipeActions {
                    Button(role: .destructive) { withAnimation { deleteReminder(reminder)
                    }} label: { Text("Delete") }
                    Button {withAnimation {  editReminder(editReminderID: reminder.id)
                    } } label: { Text("Edit") }
                })
        case .routine(let routine):
            return AnyView(RoutineCellView(routine: routine, currentDay: currentDay.first, opacity: 9,color: getTextColor(for: Color(hex: routine.colorHex) ?? .white), modelContext: modelContext, currentActivities: currentActivities)
                .swipeActions {
                    Button(role: .destructive) {withAnimation{
                        deleteRoutine(routine)
                    } } label: { Text("Delete") }
                    Button { withAnimation {
                        editRoutine(editRoutineID: routine.id)
                    } } label: { Text("Edit") }
                })
        }
    }
    // MARK: - Computed Properties
    private var hasCompletedActivities: Bool {
        currentActivities.count > 0
    }
    
    private var hasPendingActivities: Bool {
        !filteredIncompleteActivities.isEmpty
    }
    
    private var filteredIncompleteActivities: [CombinedActivity] {
        return getPendingAndXmardownCombined(reminders: reminders, routines: routines)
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
                addOrUpdateTodayActivity()
            }
        }
        
        // Reset input fields and state
        resetInputItem()
    }
    private func handleEditActivity() {
        if let editActivityID = addVModal.editActivityID {
            editTodayActivity(editActivityID: editActivityID)
        } else if let _ = addVModal.editRoutineID {
            editSubRoutine()
        } else if let _ = addVModal.editReminderID {
            editSubReminder()
        }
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
        let startOfDay = Calendar.current.startOfDay(for: Date())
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
        print("newReminder.recurrenceDays: \(newReminder.recurrenceDays)")
            modelContext.insert(newReminder)
            saveContext()
    }
    
    // MARK: - Add or Update Routine
    func addRoutine() {
        guard !addVModal.activityString.isEmpty else { return }
        mainVModel.incrementLiveActivitySize()
        let newRoutine =
        RoutineDataModel(id: UUID(), startDate: Date(), time: addVModal.selectedTime, statusString: "pending" , title: addVModal.activityString, selectedDays: addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ","), colorHex: addVModal.color.toHex() ?? "#FFFFFF", category: addVModal.allSeletedCategories, notes: addVModal.notes)
        modelContext.insert(newRoutine)
        saveContext()
    }
    
    // MARK: - Add or Update Today Activity
    func addOrUpdateTodayActivity() {
        guard !addVModal.activityString.isEmpty else { return }
        let newActivity = ActivityTaskModel(id:  UUID(), name: addVModal.activityString, colorHex: addVModal.color.toHex() ?? "#FFFFFF", startTime:addVModal.selectedDate, complationTime: Date(), taskType: .today,notes: addVModal.notes,category: addVModal.allSeletedCategories)
        if !currentActivities.contains(where: { $0.id == newActivity.id }) {
            modelContext.insert(newActivity)
        }
        saveContext()
    }
    
    // MARK: - Delete Activity
    func deleteActivity(_ activity: ActivityTaskModel) {
        if let currentActivities = currentActivities.first(where: { $0.id == activity.id }) {
            modelContext.delete(currentActivities)
        }
        addVModal.redoActivity = activity
        
        if activity.taskType == .reminder {
            if let reminder = reminders.first(where: { $0.id == activity.id }) {
                deleteReminder(reminder)
            }
        } else if activity.taskType == .routine {
            if let routine = routines.first(where: { $0.id == activity.id }) {
                deleteRoutine(routine)
            }
        } else {
            showRedoButtonWithTimer()
        }
        saveContext()
    }
    
    // MARK: - Delete Reminder
    func deleteReminder(_ reminder: ReminderDataModel) {
        showRedoButtonWithTimer()
        addVModal.redoReminder = reminder
        reminder.isDeleted = true
        updateCurrentDayAfterDeletion(with: reminder.status)
        saveContext()
    }
    
    // MARK: - Delete Routine
    func deleteRoutine(_ routine: RoutineDataModel) {
        showRedoButtonWithTimer()
        addVModal.redoRoutine = routine
        routine.isDeleted = true
        updateCurrentDayAfterDeletion(with: routine.status)
        saveContext()
    }
    // MARK: - Edit Today Activity
    func editTodayActivity(editActivityID: UUID) {
        if let currentActivities = currentActivities.first(where: { $0.id == editActivityID}) {
            currentActivities.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
            currentActivities.complationTime = Date()
            currentActivities.startTime = addVModal.selectedTime
            currentActivities.text = addVModal.activityString
            currentActivities.notes = addVModal.notes
            currentActivities.category?.removeAll()
            addVModal.allSeletedCategories.forEach {
                currentActivities.category?.append($0)
            }
            if currentActivities.taskType == .routine {
                currentActivities.daysOfWeek = addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
                let routine = routines.first { $0.id == editActivityID}
                if let routine {
                    routine.text = addVModal.activityString
                    routine.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
                    routine.selectedDays =  addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
                    routine.time = addVModal.selectedTime
                    routine.notes = addVModal.notes
                }
            }
            if currentActivities.taskType == .reminder {
                let reminder = reminders.first { $0.id == editActivityID }
                if let reminder {
                    reminder.text = addVModal.activityString
                    reminder.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
                    reminder.time = addVModal.selectedTime
                    reminder.notes = addVModal.notes
                }
            }
        }
        saveContext()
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
    }
    
    // MARK: - Edit Reminder
    func editReminder(editReminderID: UUID) {
        if let reminder = reminders.first(where: { $0.id == editReminderID }) {
            addVModal.taskType = .reminder
            addVModal.isEditing = true
            addActivity.toggle()
            addVModal.activityString = reminder.text
            addVModal.color = Color(hex: reminder.colorHex) ?? .gray
            addVModal.selectedDate = reminder.startDate
            addVModal.selectedTime = reminder.time ?? Date()
            addVModal.notes = reminder.notes ?? ""
            addVModal.editReminderID = reminder.id
            addVModal.allSeletedCategories = reminder.category ?? []
        }
    }
    // MARK: - Edit Reminder
    func editSubReminder() {
        if let reminder = reminders.first(where: { $0.id == addVModal.editReminderID }) {
            reminder.text = addVModal.activityString
            reminder.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
            reminder.startDate = addVModal.selectedDate
            reminder.time = addVModal.selectedTime
            reminder.notes = addVModal.notes
            reminder.category?.removeAll()
            addVModal.allSeletedCategories.forEach {
                reminder.category?.append($0)
            }
            saveContext()
        }
        
    }
    
    // MARK: - Edit Routine
    func editRoutine(editRoutineID: UUID) {
        if let routine = routines.first(where: { $0.id == editRoutineID }) {
            addVModal.taskType = .routine
            addVModal.isEditing = true
            addActivity.toggle()
            addVModal.activityString = routine.text
            addVModal.color = Color(hex: routine.colorHex) ?? .gray
            addVModal.selectedTime = routine.time ?? Date()
            addVModal.selectedDays = Set(DayOfWeek.from(strings: routine.selectedDays))
            addVModal.notes = routine.notes ?? ""
            addVModal.editRoutineID = routine.id
            addVModal.allSeletedCategories = routine.category ?? []
            
        }
        
    }
    // MARK: - Edit Routine
    func editSubRoutine() {
        if let routine = routines.first(where: { $0.id == addVModal.editRoutineID }) {
            routine.startDate = addVModal.selectedDate
            routine.time = addVModal.selectedTime
            routine.selectedDays = addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
            routine.text = addVModal.activityString
            routine.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
            routine.notes = addVModal.notes
            routine.category?.removeAll()
            addVModal.allSeletedCategories.forEach {
                routine.category?.append($0)
            }
            saveContext()
        }
        
    }
    /// Updates the current day's status based on the given status.
    /// - Parameter status: The completion status to evaluate.
    /// - Returns: The updated status for the current day.
    private func updateCurrentDayIfNeeded(with status: CompletionStatus) -> Status {
        mainVModel.decrementLiveActivitySize() // Decrement the activity count.
        
        switch status {
        case .complete:
            mainVModel.decrementLiveComplatedActivitySize()
            return evaluateStatus()
        case .pending:
            return evaluateStatus()
        case .xmardown:
            if mainVModel.liveComplatedActivitySize == 0 {
                return .xmark
            }
            return evaluateStatus()
        }
    }
    
    // MARK: - Update Current Day
    private func updateCurrentDayAfterDeletion(with status: CompletionStatus) {
        guard let currentDay = currentDay.first else { return }
        currentDay.status = updateCurrentDayIfNeeded(with: status)
    }
    
    
    private func saveContext() {
        do {
            try modelContext.save()
            print("Context saved successfully!")
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
        }
    }
}

// MARK: - CombinedActivity Enum
enum CombinedActivity: Identifiable {
    case reminder(ReminderDataModel)
    case routine(RoutineDataModel)
    
    var id: UUID {
        switch self {
        case .reminder(let reminder): return reminder.id
        case .routine(let routine): return routine.id
        }
    }
}


extension TodayTasksView {
    /// Evaluates the current day's status based on live activity counts.
    private func evaluateStatus() -> Status {
        if mainVModel.isActivitiesCompleted() && mainVModel.liveComplatedActivitySize != 0 {
            return .checked
        } else if mainVModel.liveComplatedActivitySize > 0 {
            return .neutral
        }
        return .none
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

fileprivate struct SubmitButton: View {
    let color: Color
    let isEditing: Bool
    let action: () -> Void
    var body: some View {
        Button {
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
                createNewActivity.toggle()
            }
        } label: {
            if createNewActivity {
                SubHeaderTitleView(title:"Cancel")
            } else {
                SubHeaderIconView(iconName: AppConstants.IconNames.plus)
            }
            
            
        }
    }
}

/// Function to check if the first date is older than the second date
private func isDateOlder(_ firstDate: Date, than currentDate: Date) -> Bool {
    return firstDate < currentDate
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
