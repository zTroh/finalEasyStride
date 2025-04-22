//
//  ReminderView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 12/17/24.
//

import SwiftUI
import Combine
import SwiftData


struct ReminderView: View {
    // MARK: - Properties
    
    @State private var addVModal = AddActivityModelView()
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Query(filter: EasyStride.currentPredicate()) private var currentDay: [EasyStride]
    /// All curent day activities
    @Query(filter: ActivityTaskModel.returnAllReminders()) private var reminders: [ActivityTaskModel]
    @Environment(\.modelContext) private var modelContext: ModelContext
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    
    @State private var path: [TaskFlowRoute] = []
    @Environment(\.presentationMode) var presentationMode
    @State private var viewState: TodayTasksViewState = .idle
    @State private var addActivity = false
    @State private var showAlert = false
    @State private var showRequiredText = false
    @State private var showRoutineRequiredText = false
    @State private var showRCategorySheet = false
    @State private var showRedoButton = false
    @State private var timer:Timer?
    // MARK: - Body
    var body: some View {
            ZStack(alignment: .bottom) {
                if reminders.isEmpty == false {
                    List {
                        filteredIncompleteActivitiesSection
                    }
                    .listStyle(.grouped)
                } else {
                    ContentUnavailableView(AppConstants.AppMessage.noActivity,
                                           systemImage: AppConstants.IconNames.taskComplatedTask,
                                           description: Text("You don't have any reminder activities yet.")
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
                            CreateNewTaskFieldView(addVModal: addVModal, path: $path,visibleTypes: [TaskType.reminder], settingVModel: settingVModel, showRequiredText: showRequiredText,showRoutineRequiredText: showRoutineRequiredText, modelContext: modelContext)
                            Divider()
                            SubmitButton(color: addVModal.color, isEditing: addVModal.isEditing, action: handleAddOrUpdateActivity)
                        }
                    }
                    .padding()
                    .navigationDestination(for: TaskFlowRoute.self) { route in
                        switch route {
                        case .selectCategory:
                            SelectCategoryView(addVModal: addVModal, path: $path, color: settingVModel.selectedAccentColor)
                        case .createNewCategory:
                            SFCategorySelectionView(addVModal: addVModal, modelContext: modelContext)
                        }
                    }
                }
                
                .presentationDetents([.medium, .large])
            })
            .onAppear {
                
            }
            .onDisappear {
                resetInputItem()
            }
            .navigationTitle("Reminders")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    AddButton(createNewActivity: $addActivity, color: settingVModel.selectedAccentColor)
                    
                }
                ToolbarItem(placement: .topBarLeading) {
                    
                }
            }
        
    }
    // MARK: - Redo Action
    
    /// Handles the redo logic for restoring the last action.
    private func redoLastAction() {
        withAnimation(.spring()) {
            if let activity = addVModal.redoActivity {
                modelContext.insert(activity)
                modelContext.insert(activity.reminder!)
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
    
    private var filteredIncompleteActivitiesSection: some View {
        Group {
            if !reminders.isEmpty {
                Section(header: HeaderTitleView(title: "", bold: true)) {
                    ForEach(reminders) { activity in
                        TaskItemView(activity: activity, currentDay: currentDay.first)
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
                return
            case .today:
                return
            }
        }
        
        // Reset input fields and state
        resetInputItem()
    }
    /// Handles editing an activity based on its type and conditions.
    /// - Ensures that only valid activities are processed.
    /// - Prevents editing past activities unless conditions are met.
    /// - Handles different activity types: reminders, routines, and others.
    private func handleEditActivity() {
        // Ensure there is an activity to edit; otherwise, exit early.
        guard let activity = addVModal.redoActivity else { return }
        
        switch activity.taskType {
        case .reminder:
            // Only edit if the selected date is today or in the future.
            if !isDateOder(firstDate: addVModal.selectedDate) && activity.isComplete != .complete {
                editTodayActivity()
            }
            
        case .routine:
            // Ensure the activity has associated days of the week; otherwise, proceed with editing.
            guard let daysOfWeek = activity.daysOfWeek else {
                editTodayActivity()
                return
            }
            
            // Convert the selected days into a comma-separated string.
            let selectedDaysString = addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
            
            // If the routine's days match the selected days OR it's incomplete, allow editing.
            if daysOfWeek == selectedDaysString || activity.isComplete != .complete {
                editTodayActivity()
            }
            
            // Additionally, allow editing if the activity is already completed and today matches one of the selected days.
            if activity.isComplete == .complete && isCurrentWeekDay(weeks: selectedDaysString) {
                editTodayActivity()
            }
            
        default:
            // Handle all other activity types with default editing behavior.
            editTodayActivity()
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
        guard !addVModal.activityString.isEmpty, !isDateOder(firstDate:  addVModal.selectedDate) else { return }
        let newReminder = ReminderDataModel(
            id: UUID(),
            startDate: addVModal.selectedDate,
            time: addVModal.selectedTime,
            text: cleanUpSpacing(from: addVModal.activityString,maxLength: addVModal.maxCharacterLimit),
            status: .pending,
            colorHex: addVModal.color.toHex() ?? "#FFFFFF", icon: "", category: addVModal.allSeletedCategories,
            notes: cleanUpSpacing(from: addVModal.notes,maxLength: addVModal.maxCharacterLimit)
        )
        let newActivityTask = ActivityTaskModel(
            id: newReminder.id,
            name: cleanUpSpacing(from: addVModal.activityString,maxLength: addVModal.maxCharacterLimit),
            colorHex: addVModal.color.toHex() ?? "#FFFFFF",
            startTime: newReminder.startDate,
            complationTime: nil,
            daysOfWeek: nil,
            taskType: .reminder,
            notes: cleanUpSpacing(from: addVModal.notes,maxLength: addVModal.maxCharacterLimit),
            category: addVModal.allSeletedCategories
        )
        newActivityTask.reminder = newReminder
        
        modelContext.insert(newReminder)
        modelContext.insert(newActivityTask)
        updateDayStatusForCreatedReminderAndRoutine()
        saveContext(modelContext: modelContext)
    }
    // MARK: - Add or Update Today Activity
    func addTodayActivity() {
        
        guard !addVModal.activityString.isEmpty else { return }
        mainVModel.incrementNumberOfActivity()
        let newActivity = ActivityTaskModel(id:  UUID(), name: cleanUpSpacing(from: addVModal.activityString,maxLength: addVModal.maxCharacterLimit), colorHex: addVModal.color.toHex() ?? "#FFFFFF", startTime:Date(), complationTime: Date(), taskType: .today,notes: cleanUpSpacing(from: addVModal.notes,maxLength: addVModal.maxCharacterLimit),isComplete: .complete,isCompleteString: true, regular: true, category: addVModal.allSeletedCategories)
        if mainVModel.dayStatus == nil {
            createNewCurrentDay(with: .complete)
        } else {
            mainVModel.dayStatus?.status = updateCurrentDayIfNeeded(with: .complete)
        }
        modelContext.insert(newActivity)
        saveContext(modelContext: modelContext)
    }
    private func updateDayStatusForCreatedReminderAndRoutine() {
        let startOfDay = Calendar.current.startOfDay(for: Date.now)
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        // Include items with a date between the start and end of the current day.
        if (addVModal.selectedDate >= startOfDay && addVModal.selectedDate <= endOfDay) {
            mainVModel.incrementNumberOfActivity()
            if mainVModel.dayStatus != nil {
                if mainVModel.complatedActivity > 0 {
                    mainVModel.dayStatus?.status = .neutral
                }
            }
        }
    }
    
    // MARK: - Delete Activity
    func deleteActivity(_ activity: ActivityTaskModel) {
        addVModal.redoActivity = activity
        if let reminder = activity.reminder {
            modelContext.delete(reminder)
        }
        modelContext.delete(activity)
        mainVModel.decrementNumberOfActivity()
        if mainVModel.dayStatus == nil {
            createNewCurrentDayDelete(with: activity.isComplete)
        } else {
            mainVModel.dayStatus?.status = updateCurrentDayIfNeededForDeletion(with: activity.isComplete)
        }
        //        // **🔹 Show Redo Button when deleting**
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
        addVModal.redoActivity?.activityText = cleanUpSpacing(from: addVModal.activityString,maxLength: addVModal.maxCharacterLimit)
        addVModal.redoActivity?.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
        addVModal.redoActivity?.complationTime = Date()
        addVModal.redoActivity?.startTime = addVModal.selectedTime
        addVModal.redoActivity?.category?.removeAll()
        addVModal.redoActivity?.category = addVModal.allSeletedCategories
        addVModal.redoActivity?.notes = cleanUpSpacing(from: addVModal.notes,maxLength: addVModal.maxCharacterLimit)
        
        if let activity = addVModal.redoActivity {
            activity.reminder?.activityText = cleanUpSpacing(from: addVModal.activityString,maxLength: addVModal.maxCharacterLimit)
            activity.reminder?.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
            activity.startTime = addVModal.selectedDate
            activity.reminder?.startDate = addVModal.selectedDate
            activity.reminder?.time = addVModal.selectedTime
            activity.reminder?.category?.removeAll()
            activity.reminder?.category = addVModal.allSeletedCategories
            activity.reminder?.notes = cleanUpSpacing(from: addVModal.notes,maxLength: addVModal.maxCharacterLimit)
        }
        saveContext(modelContext: modelContext)
    }
    
    
    // MARK: - Edit Activity
    func editActivity(_ activity: ActivityTaskModel) {
        addVModal.isEditing = true
        addActivity.toggle()
        addVModal.activityString = activity.activityText
        addVModal.color = Color(hex: activity.colorHex) ?? .gray
        addVModal.selectedTime = activity.startTime
        addVModal.editActivityID = activity.id
        addVModal.taskType = activity.taskType ?? .today
        addVModal.notes = activity.notes ?? ""
        addVModal.allSeletedCategories = activity.category ?? []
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
        switch status {
        case .complete:
            // Decrement the count of completed activities
            mainVModel.incrementComplatedActivity()
            // If all activities are complete and there are still live activities
            if mainVModel.isActivitiesCompleted() && mainVModel.complatedActivity > 0 && mainVModel.numberOfActivity > 0 {
                return .checked
            }
            // If there are still some completed activities but not all
            else if mainVModel.complatedActivity > 0 {
                return .neutral
            }
            // No completed or live activities remaining
            return .none
            
        case .pending:
            // Check if all activities are complete or there are no live activities
            if mainVModel.isActivitiesCompleted() && mainVModel.complatedActivity > 0 && mainVModel.numberOfActivity > 0 {
                return .checked
            }
            // If there are no live or completed activities
            else if mainVModel.numberOfActivity == 0 && mainVModel.complatedActivity == 0 {
                return .none
            }
            // If some activities are completed
            else if mainVModel.complatedActivity > 0 {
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
        
        switch status {
        case .complete:
            // Decrement the count of completed activities
            mainVModel.decrementComplatedActivity()
            
            // If all activities are complete and there are still live activities
            if mainVModel.isActivitiesCompleted() && mainVModel.complatedActivity > 0 && mainVModel.numberOfActivity > 0 {
                return .checked
            }
            // If there are still some completed activities but not all
            else if mainVModel.complatedActivity > 0 {
                return .neutral
            }
            // No completed or live activities remaining
            return .none
            
        case .pending:
            // Check if all activities are complete or there are no live activities
            if mainVModel.isActivitiesCompleted() && mainVModel.complatedActivity > 0 && mainVModel.numberOfActivity > 0 {
                return .checked
            }
            // If there are no live or completed activities
            else if mainVModel.numberOfActivity == 0 && mainVModel.complatedActivity == 0 {
                return .none
            }
            // If some activities are completed
            else if mainVModel.complatedActivity > 0 {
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
    var color: Color
    var body: some View {
        Button {
            withAnimation {
                triggerVibration(for: .impactOccurred)
                createNewActivity.toggle()
            }
        } label: {
            SubHeaderTitleView(title: createNewActivity ?  "Cancel" : "Add", color: color)
        }
    }
}


//#Preview {
//    ReminderView()
//}
