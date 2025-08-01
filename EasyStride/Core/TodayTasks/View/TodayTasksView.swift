
import SwiftUI
import SwiftData



// MARK: - Navigation Routes
enum TaskFlowRoute: Hashable {
    case selectCategory
    case createNewCategory
}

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
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true
    @Environment(AddActivityModelView.self) private var addVModal: AddActivityModelView
    @Environment(HistoryViewModel.self) private var historyVModel: HistoryViewModel
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.modelContext) private var modelContext: ModelContext
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    @Query(filter: EasyStride.currentPredicate()) private var currentDay: [EasyStride]
    @Query(filter: ActivityTaskModel.allCurrentActivityiesWithSpontaneous()) private var currentActivities: [ActivityTaskModel]
//    @Query(filter: ActivityTaskModel.allTodayincomplatedActivities()) private var incomplatedActivities: [ActivityTaskModel]
    
    @State private var path: [TaskFlowRoute] = []
    
    
    @State private var viewState: TodayTasksViewState = .idle
    @State private var addActivity = false
    @State private var showAlert = false
    @State private var showRequiredText = false
    @State private var showRoutineRequiredText = false
    @State private var showRCategorySheet = false
    @State private var showRedoButton = false
    @State private var timer:Timer?
    var showExitButton: Bool = true
    @State private var alert: AppAlert?
    
    var filterForCompletedActivities: [ActivityTaskModel] {
        currentActivities.filter { $0.isCompleteString }
    }
    var filterForIncomplatedActivitied: [ActivityTaskModel] {
        currentActivities.filter { !$0.isCompleteString }
    }
    
    // MARK: - Body
    var body: some View {
        if showExitButton {
            NavigationStack {
                ZStack(alignment: .bottom) {
                    
                    if !filterForIncomplatedActivitied.isEmpty || !currentActivities.isEmpty {
                        List {
                            completedActivitiesSection
                            filteredIncompleteActivitiesSection
                        }
                        .listStyle(.grouped)
                    } else {
                        ContentUnavailableView(AppConstants.AppMessage.noActivity,
                                               systemImage: AppConstants.IconNames.taskComplatedTask,
                                               description: Text("You don't have any activities yet. Click the add button!")
                        )
                        .onTapGesture {
                            withAnimation {
                                if settingVModel.inAppHaptics {
                                    triggerVibration(for: .impactOccurred)
                                }
                                
                                addActivity.toggle()
                            }
                        }
                    }
                    // Integrate the RedoButtonView
                    RedoButtonView(viewState: $viewState, timer: $timer) {
                        // Define what happens when the redo button is tapped
                        triggerVibration(for: .impactOccurred)
                        redoLastAction()
                    }
                }
                .reusableAlert($alert)
                .sheet(isPresented: $addActivity, onDismiss: {
                    if addVModal.isEditing {
                        resetInputItem()
                    }
                }, content: {
                    NavigationStack(path: $path) {
                        ScrollView(.vertical, showsIndicators: false) {
                            VStack {
                                CreateNewTaskFieldView(addVModal: addVModal, path: $path, settingVModel: settingVModel, showRequiredText: showRequiredText,showRoutineRequiredText: showRoutineRequiredText, modelContext: modelContext)
                                    .navigationDestination(for: TaskFlowRoute.self) { route in
                                        switch route {
                                        case .selectCategory:
                                            SelectCategoryView(settingVModel: settingVModel, addVModal: addVModal,path: $path, enableVibration: settingVModel.inAppHaptics, color: addVModal.color)
                                        case .createNewCategory:
                                            SFCategorySelectionView(addVModal: addVModal, modelContext: modelContext)
                                            
                                        }
                                    }
                                SubmitButton(color: addVModal.color, isEditing: addVModal.isEditing, enablevibration: settingVModel.inAppHaptics, action: handleAddOrUpdateActivity)
                                    .reusableAlert($alert)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .accentColor(settingVModel.selectedAccentColor)
                    .presentationDetents([.large])
                })
                .onDisappear {
                    resetInputItem()
                }
                .navigationTitle("Today Tasks")
                .navigationBarTitleDisplayMode(.inline)
                .customNavigationBarColor(titleColor: UIColor(settingVModel.selectedAccentColor))
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        AddButton(createNewActivity: $addActivity, enablevibration: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor)
                            .onAppear {
                                if showExitButton {
                                    addActivity  = true
                                }
                            }
                    }
                    if showExitButton {
                        ToolbarItem(placement: .topBarLeading) {
                            SubNavigationCloseButtonView(presentationMode: presentationMode, enableVibration: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor)
                            
                        }
                    }
                    
                }
            }
        } else {
            ZStack(alignment: .bottom) {
                
                if !filterForIncomplatedActivitied.isEmpty || !currentActivities.isEmpty {
                    List {
                        completedActivitiesSection
                        filteredIncompleteActivitiesSection
                    }
                    .listStyle(.grouped)
                } else {
                    ContentUnavailableView(AppConstants.AppMessage.noActivity,
                                           systemImage: AppConstants.IconNames.taskComplatedTask,
                                           description: Text("You don't have any activities yet. Click the add button!")
                    )
                    .onTapGesture {
                        withAnimation {
                            if settingVModel.inAppHaptics {
                                triggerVibration(for: .impactOccurred)
                            }
                            
                            addActivity.toggle()
                        }
                    }
                }
                // Integrate the RedoButtonView
                RedoButtonView(viewState: $viewState, timer: $timer) {
                    // Define what happens when the redo button is tapped
                    if settingVModel.inAppHaptics {
                        triggerVibration(for: .impactOccurred)
                    }
                    redoLastAction()
                }
            }
            .reusableAlert($alert)
            .sheet(isPresented: $addActivity, onDismiss: {
                if addVModal.isEditing {
                    resetInputItem()
                }
            }, content: {
                NavigationStack(path: $path) {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack {
                            CreateNewTaskFieldView(addVModal: addVModal, path: $path, settingVModel: settingVModel, showRequiredText: showRequiredText,showRoutineRequiredText: showRoutineRequiredText, modelContext: modelContext)
                                .navigationDestination(for: TaskFlowRoute.self) { route in
                                    switch route {
                                    case .selectCategory:
                                        SelectCategoryView(settingVModel: settingVModel,addVModal: addVModal,path: $path,enableVibration: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor)
                                    case .createNewCategory:
                                        SFCategorySelectionView(addVModal: addVModal, modelContext: modelContext)
                                    }
                                }
                            SubmitButton(color: addVModal.color, isEditing: addVModal.isEditing,enablevibration: settingVModel.inAppHaptics, action: handleAddOrUpdateActivity)
                                .reusableAlert($alert)
                        }
                    }
                    .padding(.horizontal)
                    
                }
                .accentColor(settingVModel.selectedAccentColor)
                .presentationDetents([.large])
            })
            .onDisappear {
                resetInputItem()
            }
            .navigationTitle("Today Tasks")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    AddButton(createNewActivity: $addActivity,enablevibration: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor)
                        .onAppear {
                            if showExitButton {
                                addActivity = true
                            }
                        }
                }
                if showExitButton {
                    ToolbarItem(placement: .topBarLeading) {
                        SubNavigationCloseButtonView(presentationMode: presentationMode,enableVibration: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor)
                        
                    }
                }
                
            }
            
        }
        
    }
    // MARK: - Redo Action
    /// Restores the most recently deleted activity and its linked model (routine or reminder), if available.
    /// Triggers animation and persists the change.
    private func redoLastAction() {
        withAnimation(.spring()) {
            guard let activity = addVModal.redoActivity else { return }
            
            // Restore soft-deleted linked model based on task type
            if activity.taskType == .routine {
                activity.routine?.isDeleted = false
                activity.isDeletedString = DeleteRull.notDeleted.rawValue
            }
            
            // Restore main activity
            activity.isDeleted = false
            activity.isDeletedString = DeleteRull.notDeleted.rawValue
            
            // Persist the change and remove redo prompt
            attemptSaveContext(context: modelContext) {  generatedAlert in
                alert = generatedAlert
            }
           if notificationsEnabled {
               scheduleNotification(for: activity, titlle: activity.taskType ?? .routine)
            }
            dismissRedoButton()
        }
    }
    
    /// Displays the redo button for 5 seconds before automatically dismissing it.
    private func showRedoButtonWithTimer() {
        viewState = .showRedoButton
        
        // Cancel any existing timer before starting a new one
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 5, repeats: false) { _ in
            withAnimation {
                dismissRedoButton()
            }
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
                    ForEach(filterForCompletedActivities) { activity in
                        ToDayComplatedActivityCellView(settingVModel: settingVModel,activity: activity,activities:currentActivities,  modelContext: modelContext, presentationMode: presentationMode)
                            .swipeActions {
                                Button(role: .destructive) { withAnimation {
                                    if settingVModel.inAppHaptics {
                                        triggerVibration(for: .impactOccurred)
                                    }
                                    deleteActivity(activity)
                                }} label: {
                                    MainIconView(iconName: AppConstants.IconNames.trashCan)
                                }
                                Button {withAnimation{
                                    if settingVModel.inAppHaptics {
                                        triggerVibration(for: .impactOccurred)
                                    }
                                    editActivity(activity)} } label: {
                                        MainIconView(iconName: AppConstants.IconNames.edit)
                                    }
                            }
                    }
                    
                }
            } else {
                ContentUnavailableView(AppConstants.AppMessage.completedActivities,
                                       systemImage: AppConstants.IconNames.taskComplatedTask,
                                       description: Text("You have not completed any of your activities yet.")
                )
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
    
    private var filteredIncompleteActivitiesSection: some View {
        Group {
            if !filterForIncomplatedActivitied.isEmpty {
                Section(header: HeaderTitleView(title: "Incomplete", bold: true)) {
                    ForEach(filterForIncomplatedActivitied) { activity in
                        TaskItemView(activity: activity,activities:currentActivities, currentDay: currentDay.first, date: nil)
                            .swipeActions {
                                Button(role: .destructive) { withAnimation {
                                    triggerVibration(for: .impactOccurred)
                                    deleteActivity(activity)
                                }} label: {
                                    MainIconView(iconName: AppConstants.IconNames.trashCan)
                                }
                                Button {withAnimation{
                                    triggerVibration(for: .impactOccurred)
                                    editActivity(activity)} } label: {
                                        MainIconView(iconName: AppConstants.IconNames.edit)
                                    }
                            }
                    }
                }
            } else if filterForIncomplatedActivitied.isEmpty {
                // Show a message when all activities are completed.
                ContentUnavailableView(AppConstants.AppMessage.allActvitiesCompleted,
                                       systemImage: AppConstants.IconNames.taskAllComplatedTask,
                                       description: Text("Great job! You have completed all your activities.")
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
    
    // MARK: - Add or Update Activity
    /// Determines whether to create a new activity or update an existing one,
    /// based on the editing state and selected task type.
    /// Handles validation, task type routing, and input reset.
    private func handleAddOrUpdateActivity() {
        // ✅ 1. Validate activity title (required for all tasks)
        guard !addVModal.activityString.isEmpty else {
            showRequiredText = true
            return
        }
        
        // ✅ 2. Validate routine-specific requirement: at least one day selected
        if addVModal.taskType == .routine,
           addVModal.selectedDays.isEmpty {
            showRoutineRequiredText = true
            return
        }
        
        // ✅ 3. If editing an existing task, update it
        if addVModal.isEditing {
            handleEditActivity()
        } else {
            // ✅ 4. Otherwise, create a new task based on type
            switch addVModal.taskType {
            case .reminder:
                addReminder()
            case .routine:
                addRoutine()
            case .today:
                addTodayActivity()
            }
        }
    }
    
    // MARK: - Handle Edit Activity
    /// Determines if the activity is eligible for editing based on its type, status, and selected date values.
    /// Ensures routines can only be edited under valid conditions, and prevents editing past-due reminders.
    private func handleEditActivity() {
        // ✅ Make sure there's an activity selected for editing
        guard let activity = addVModal.redoActivity else {
            alert = AppAlert(
                title: "No Activity Found",
                message: "Something went wrong while loading the task. Please try again.",
                cancelText: "Okay"
            )
            return
        }
        
        switch activity.taskType {
        case .reminder:
            // ✅ Block editing if the reminder is already completed or the selected date is in the past
            guard !isDateOder(firstDate: addVModal.selectedDate),
                  activity.isComplete != .complete else {
                alert = AppAlert(
                    title: "Edit Not Allowed",
                    message: "You can only edit reminders that are not completed and scheduled for today or later.",
                    cancelText: "Okay"
                )
                return
            }
            
            // ✅ If selected date is today, ensure selected time hasn't already passed
            if Calendar.current.isDateInToday(addVModal.selectedDate) {
                let now = Date()
                let calendar = Calendar.current
                
                // Combine selected date and selected time into a full Date object
                let selectedDateTime = calendar.date(
                    bySettingHour: calendar.component(.hour, from: addVModal.selectedTime),
                    minute: calendar.component(.minute, from: addVModal.selectedTime),
                    second: 0,
                    of: addVModal.selectedDate
                ) ?? addVModal.selectedDate
                
                // If combined datetime is before now, block the edit
                guard selectedDateTime >= now else {
                    alert = AppAlert(
                        title: "Invalid Time",
                        message: "You can't set a reminder for a time that has already passed today.",
                        cancelText: "Understood"
                    )
                    return
                }
            }
            
            // ✅ All checks passed — allow editing
            editTodayActivity()
            
        case .routine:
            // ✅ Ensure the routine has days assigned
            guard let daysOfWeek = activity.daysOfWeek else {
                alert = AppAlert(
                    title: "Missing Days",
                    message: "This routine has no assigned days. Please reselect the days before editing.",
                    cancelText: "Got it"
                )
                return
            }
            
            // ✅ Build a comparable selected days string and check the end date
            let selectedDaysString = addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
            let computedStartDate = nextValidWeekday(from: addVModal.selectedDays, weekStart: historyVModel.weekStart)
            
            guard isSameDate(firstDate: addVModal.endDate) || !isDateOlder(addVModal.endDate, than: computedStartDate) else {
                alert = AppAlert(
                    title: "Invalid End Date",
                    message: "The end date must be the same as or later than the routine’s start date.",
                    cancelText: "Okay"
                )
                return
            }
            
            // ✅ Condition A: Allow editing if same days or incomplete
            let isEligibleDueToMatchOrPending =
            (daysOfWeek == selectedDaysString || activity.isComplete != .complete)
            
            if isEligibleDueToMatchOrPending {
                editTodayActivity()
                return
            }
            
            // ✅ Condition B: Allow editing if today is a selected day for a completed routine
            let isTodaySelected = isCurrentWeekDay(weeks: selectedDaysString)
            
            if activity.isComplete == .complete,
               isTodaySelected {
                editTodayActivity()
                return
            }
            
            // ❌ Otherwise, editing is blocked
            alert = AppAlert(
                title: "Edit Not Allowed",
                message: "This routine can’t be edited because its settings don’t match today or it’s already completed.",
                cancelText: "Okay"
            )
            
        default:
            // ✅ For any other task type, editing is allowed
            editTodayActivity()
        }
    }
    
    // MARK: - Reset Modal State
    /// Resets editing-related flags and closes the add/edit activity sheet.
    private func resetModalState() {
        addVModal.isEditing = false
        addVModal.editActivityID = nil
        addVModal.editRoutineID = nil
        addVModal.editReminderID = nil
        showAlert = false
        addActivity = false
    }
    
    // MARK: - Reset Input Fields
    /// Clears the form values for creating or editing an activity.
    /// Also resets modal editing state and any validation errors.
    private func resetInputItem() {
        // Clear input fields
        addVModal.activityString = ""
        addVModal.selectedTime = Date()
        addVModal.selectedDate = Date()
        addVModal.selectedDays = []
        addVModal.notes = ""
        addVModal.endDate = Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date()
        addVModal.allSeletedCategories = []
        showRequiredText = false
        
        // Reset validation flags
        showRoutineRequiredText = false
        
        // Reset modal editing state
        resetModalState()
    }
    
    
    // MARK: - Add or Update Reminder
    /// Creates and inserts a one-time reminder task along with its linked `ReminderDataModel`.
    /// Ensures the title is not empty, the selected date is not in the past,
    /// and the selected time is not in the past if the date is today.
    private func addReminder() {
        // ✅ 1. Validate that the selected date is today or in the future
        guard !isDateOder(firstDate: addVModal.selectedDate) else {
            alert = AppAlert(
                title: "Invalid Date",
                message: "You can't schedule a reminder for a date that's already passed. Please pick today or a future date.",
                cancelText: "Got it"
            )
            return
        }
        
        // ✅ 2. If date is today, validate that the selected time is not in the past
        if Calendar.current.isDateInToday(addVModal.selectedDate) {
            let now = Date()
            let selectedDateTime = Calendar.current.date(
                bySettingHour: Calendar.current.component(.hour, from: addVModal.selectedTime),
                minute: Calendar.current.component(.minute, from: addVModal.selectedTime),
                second: 0,
                of: addVModal.selectedDate
            ) ?? addVModal.selectedDate
            
            guard selectedDateTime >= now else {
                alert = AppAlert(
                    title: "Invalid Time",
                    message: "Please choose a time that hasn’t already passed.",
                    cancelText: "Okay"
                )
                return
            }
        }
        
        // ✅ 3. Prepare shared values
        let cleanedTitle = cleanUpSpacing(from: addVModal.activityString, maxLength: addVModal.maxCharacterLimit)
        let cleanedNotes = cleanUpSpacing(from: addVModal.notes, maxLength: addVModal.maxCharacterLimit)
        let hexColor = addVModal.color.toHex() ?? "#FFFFFF"
        let generatedID = UUID()
        
        // ✅ 5. Create associated ActivityTaskModel
        let newActivityTask = ActivityTaskModel(
            id: generatedID,
            name: cleanedTitle,
            colorHex: hexColor,
            startDate: addVModal.selectedDate,
            startTime: addVModal.selectedTime,
            complationTime: nil,
            daysOfWeek: nil,
            taskType: .reminder,
            notes: cleanedNotes,
            category: addVModal.allSeletedCategories,
            isReminder: true
        )
        

        // ✅ 6. Insert into model context and save
        modelContext.insert(newActivityTask)
        
        if notificationsEnabled {
            scheduleNotification(for: newActivityTask, titlle: newActivityTask.taskType ?? .routine)
        }
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
        if isSameDate(firstDate: newActivityTask.startDate) {
            updateOrCreateCurrentDayDelete(with: newActivityTask.isComplete)
        }

        
        // ✅ 7. Reset state
        resetInputItem()
    }
    private func updateOrCreateCurrentDay(with status: CompletionStatus) {
        guard let _ = currentDay.first else {
            createNewCurrentDay(with: .complete)
            return
        }
        mainVModel.dayStatus?.status = evaluateCompletionStatus(for: currentActivities)
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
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
            status: evaluateCompletionStatus(for: currentActivities),
            dateMarked: currentDate
        )
        // Insert the new `EasyStride` into the model context
        mainVModel.dayStatus = newDay
        modelContext.insert(newDay)
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }
    private func updateOrCreateCurrentDayDelete(with status: CompletionStatus) {
        guard let _ = currentDay.first else {
            return
        }
        mainVModel.dayStatus?.status = evaluateCompletionStatus(for: currentActivities)
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }
    
    private func addRoutine() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date()) // Get today at midnight

        // 🧼 Clean and prepare form input
        let cleanedTitle = cleanUpSpacing(from: addVModal.activityString, maxLength: addVModal.maxCharacterLimit)
        let cleanedNotes = cleanUpSpacing(from: addVModal.notes, maxLength: addVModal.maxCharacterLimit)
        let hexColor = addVModal.color.toHex() ?? "#FFFFFF"
        let selectedDays = addVModal.selectedDays
        let selectedDaysString = selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")

        // 🔍 Find the first valid weekday match (needed for date validation)
        let firstValidStart = nextValidWeekday(from: selectedDays, weekStart: historyVModel.weekStart)

        // ❌ Reject if the end date is earlier than the first matching weekday
        guard isSameDate(firstDate: addVModal.endDate) || !isDateOlder(addVModal.endDate, than: firstValidStart) else {
            alert = AppAlert(
                title: "Invalid End Date",
                message: "Please choose an end date that comes on or after the current date.",
                cancelText: "Okay"
            )
            return
        }

        // 🧩 Create one RoutineDataModel to link the ActivityTaskModels to
        let routineID = UUID()
        let newRoutine = RoutineDataModel(
            id: routineID,
            startDate: firstValidStart,
            time: addVModal.selectedTime,
            statusString: "pending",
            title: cleanedTitle,
            selectedDays: selectedDaysString,
            colorHex: hexColor,
            endDate: addVModal.endDate,
            category: addVModal.allSeletedCategories,
            notes: cleanedNotes
        )
        modelContext.insert(newRoutine)

        // 🗓 Create 7 ActivityTaskModels for the week
        for offset in 0..<7 {
            // 🔁 Get each day of the next 7 days starting from today
            guard let date = calendar.date(byAdding: .day, value: offset, to: today) else { continue }

            // 🧠 Get the weekday component of the date (1 = Sunday, 2 = Monday, ..., 7 = Saturday)
            var weekday = calendar.component(.weekday, from: date)

            // 📅 Adjust based on user’s week start (convert Sunday=1 to 7 if weekStart == .monday)
            if historyVModel.weekStart == .monday {
                weekday = weekday == 1 ? 7 : weekday - 1
            }

            // ✅ Only create task for days matching selectedDays
            guard selectedDays.contains(where: { $0.rawValue == weekday }) else { continue }

            // 🆔 Generate consistent ID for linking (or separate if needed)
            let taskID = UUID()

            // 📝 Create the ActivityTaskModel
            let newTask = ActivityTaskModel(
                id: taskID,
                name: cleanedTitle,
                colorHex: hexColor,
                startDate: date,
                startTime: addVModal.selectedTime,
                complationTime: nil,
                daysOfWeek: selectedDaysString,
                taskType: .routine,
                notes: cleanedNotes,
                endDate: addVModal.endDate,
                category: addVModal.allSeletedCategories
            )

            // 🔗 Link task to the single routine
            newTask.routine = newRoutine
            newRoutine.activityTaskModel?.append(newTask)

            // 💾 Insert the task into the SwiftData context
            modelContext.insert(newTask)

            // 🔔 Schedule a notification for the task if enabled
            if notificationsEnabled {
                scheduleNotification(for: newTask, titlle: newTask.taskType ?? .routine)
            }
        }

        // 💾 Save all changes
        attemptSaveContext(context: modelContext) { generatedAlert in
            alert = generatedAlert
        }
        if isSameDate(firstDate: firstValidStart) {
            updateOrCreateCurrentDayDelete(with: .pending)
        }
        // 🧹 Reset form input
        resetInputItem()
    }



    // MARK: - Add or Update Routine
    /// Creates and inserts a recurring routine task along with its linked `RoutineDataModel`.
    /// Validates required fields and ensures the end date is appropriate before saving.
//    private func addRoutine() {
//        // Compute the next valid weekday date from the selected days
//        let firstValidStart = nextValidWeekday(from: addVModal.selectedDays, weekStart: historyVModel.weekStart)
//        
//        // Ensure end date is not before the next valid start
//        guard isSameDate(firstDate: addVModal.endDate) || !isDateOlder(addVModal.endDate, than: firstValidStart) else {
//            alert = AppAlert(
//                title: "Invalid End Date",
//                message: "Please choose an end date that comes on or after the current date.",
//                cancelText: "Okay"
//            )
//            return
//        }
//        
//        // Format selected days into a string
//        let selectedDaysString = addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
//        
//        // Prepare common formatted data
//        let cleanedTitle = cleanUpSpacing(from: addVModal.activityString, maxLength: addVModal.maxCharacterLimit)
//        let cleanedNotes = cleanUpSpacing(from: addVModal.notes, maxLength: addVModal.maxCharacterLimit)
//        let hexColor = addVModal.color.toHex() ?? "#FFFFFF"
//        let generatedID = UUID()
//        
//        // Create RoutineDataModel
//        let newRoutine = RoutineDataModel(
//            id: generatedID,
//            startDate: firstValidStart,
//            time: addVModal.selectedTime,
//            statusString: "pending",
//            title: cleanedTitle,
//            selectedDays: selectedDaysString,
//            colorHex: hexColor,
//            endDate: addVModal.endDate,
//            category: addVModal.allSeletedCategories,
//            notes: cleanedNotes
//        )
//        
//        if isSameDate(firstDate: firstValidStart) {
//            // Create associated ActivityTaskModel
//            let newActivityTask = ActivityTaskModel(
//                id: generatedID,
//                name: cleanedTitle,
//                colorHex: hexColor,
//                startDate: firstValidStart,
//                startTime: addVModal.selectedTime,
//                complationTime: nil,
//                daysOfWeek: selectedDaysString,
//                taskType: .routine,
//                notes: cleanedNotes,
//                endDate: addVModal.endDate,
//                category: addVModal.allSeletedCategories
//            )
//            newActivityTask.routine = newRoutine
//            newRoutine.activityTaskModel?.append(newActivityTask)
//            modelContext.insert(newActivityTask)
//            if notificationsEnabled {
//                scheduleNotification(for: newActivityTask, titlle: newActivityTask.taskType ?? .routine)
//            }
//        }
//        // Insert both models into SwiftData and persist
//        modelContext.insert(newRoutine)
//        attemptSaveContext(context: modelContext) {  generatedAlert in
//            alert = generatedAlert
//        }
//        

//
//        // ✅ 5. Reset form and state after add or update
//        resetInputItem()
//    }
    
    // MARK: - Add or Update Today Activity
    /// Creates and inserts a one-time task marked as completed for today.
    /// This is typically used for quick, spontaneous entries that are already done.
    private func addTodayActivity() {
        // Prevent adding a task with an empty title
        guard !addVModal.activityString.isEmpty else { return }
        
        let newActivity = ActivityTaskModel(id:  UUID(), name: cleanUpSpacing(from: addVModal.activityString, maxLength: addVModal.maxCharacterLimit), colorHex: addVModal.color.toHex() ?? "#FFFFFF", startDate: Date(), startTime: Date(), complationTime: Date(), taskType: .today,notes: cleanUpSpacing(from: addVModal.notes, maxLength: addVModal.maxCharacterLimit),isComplete: .complete,isCompleteString: true, regular: true, category: addVModal.allSeletedCategories)
        modelContext.insert(newActivity)
        if notificationsEnabled {
            scheduleNotification(for: newActivity, titlle: newActivity.taskType ?? .routine)
        }
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
        updateOrCreateCurrentDay(with: .complete)

        // ✅ 5. Reset form and state after add or update
        resetInputItem()
    }
    
    // MARK: - Delete Activity
    /// Soft-deletes the provided `ActivityTaskModel` and its linked routine or reminder if applicable.
    /// Triggers the redo system and saves the deletion to SwiftData.
    private func deleteActivity(_ activity: ActivityTaskModel) {
        if userDefaultsDateIsToday() {
            // Store the activity so it can be restored by the redo button
            addVModal.redoActivity = activity
            
            // Mark related models as deleted based on task type
            if activity.taskType == .routine {
                activity.routine?.isDeleted = true
                activity.routine?.isDeletedString = DeleteRull.isDeleted.rawValue
            }
            
            // Soft-delete the activity task itself
            activity.isDeleted = true
            activity.isDeletedString = DeleteRull.isDeleted.rawValue
            
            // Show redo button and auto-dismiss after a short delay
            showRedoButtonWithTimer()
            // Persist changes to the model context
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [activity.id.uuidString])
            UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [activity.id.uuidString])
            attemptSaveContext(context: modelContext) {  generatedAlert in
                alert = generatedAlert
            }
            updateOrCreateCurrentDayDelete(with: .pending)
        } else {
            if settingVModel.inAppHaptics {
                triggerVibration(for: .impactOccurred)
            }
            presentationMode.wrappedValue.dismiss()
        }
    }
    
    // MARK: - Edit Today Activity
    private func editTodayActivity() {
        guard let activity = addVModal.redoActivity else { return }
        let nextStartDate = nextValidWeekday(from: addVModal.selectedDays, weekStart: historyVModel.weekStart)
        let isToday = isSameDate(firstDate: nextStartDate)
        if activity.taskType == .routine {
            // Compute the next valid start date based on selected days and app config
            activity.endDate = addVModal.endDate
            activity.startDate = nextStartDate
            activity.daysOfWeek = addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
            activity.routine?.endDate = addVModal.endDate
            activity.routine?.category = addVModal.allSeletedCategories
            activity.routine?.notes = cleanUpSpacing(from: addVModal.notes, maxLength: addVModal.maxCharacterLimit)
            activity.routine?.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
            activity.routine?.selectedDays = addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
            activity.routine?.time = addVModal.selectedTime
            activity.routine?.startDate = nextValidWeekday(from: addVModal.selectedDays, weekStart: historyVModel.weekStart)
            activity.routine?.activityText = cleanUpSpacing(from: addVModal.activityString, maxLength: addVModal.maxCharacterLimit)
            
            
            
        } else if  activity.taskType  == .reminder {
            activity.startDate = addVModal.selectedDate
        }
        
        activity.activityText = cleanUpSpacing(from: addVModal.activityString, maxLength: addVModal.maxCharacterLimit)
        activity.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
        activity.startTime = addVModal.selectedTime
        activity.notes = cleanUpSpacing(from: addVModal.notes, maxLength: addVModal.maxCharacterLimit)
        activity.category = addVModal.allSeletedCategories
        // **🔹 Show Redo Button when deleting**
        //        viewState = .showRedoButton
        // Start auto-dismiss timer
        
        if activity.taskType == .routine {
            if !isToday {
                // If the updated routine no longer applies to today, delete the old activity
                modelContext.delete(activity)
            }
        }
        //                showRedoButtonWithTimer()
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [activity.id.uuidString])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [activity.id.uuidString])
        if notificationsEnabled {
            scheduleNotification(for: activity, titlle: activity.taskType ?? .routine)
        }
        // ✅ 5. Reset form and state after add or update
        resetInputItem()
    }
    
    // MARK: - Edit Activity
    /// Prepares the UI to edit the selected `ActivityTaskModel`.
    /// Populates the `addVModal` state with the task's current details.
    private func editActivity(_ activity: ActivityTaskModel) {
        // Begin editing mode and present the add/edit sheet.
        let filterCategoris = activity.category?.filter { $0.isDeletedString == DeleteRull.notDeleted.rawValue } ?? []
        addVModal.isEditing = true
        addActivity = true
        // Assign basic fields from the selected activity.
        addVModal.activityString = activity.activityText
        addVModal.color = Color(hex: activity.colorHex) ?? .gray
        addVModal.selectedTime = activity.startTime
        addVModal.editActivityID = activity.id
        addVModal.taskType = activity.taskType ?? .today
        addVModal.notes = activity.notes ?? ""
        addVModal.allSeletedCategories = filterCategoris
        
        // Handle routine-specific setup: convert stored days string to a Set of DayOfWeek enums.
        if activity.taskType == .routine,
           let daysOfWeek = activity.daysOfWeek {
            addVModal.selectedDays = Set(DayOfWeek.from(strings: daysOfWeek))
            addVModal.endDate = activity.endDate ?? Date()
        }
        
        // Handle reminder-specific setup: assign stored start date.
        if activity.taskType == .reminder {
            addVModal.selectedDate = activity.startDate
        }
        
        // Store a reference to the current activity for redo tracking.
        addVModal.redoActivity = activity
    }
    // Usage in your scheduling function
    func scheduleNotification(for activity: ActivityTaskModel, titlle: TaskType) {
        // Assuming activity.startDate contains the date and activity.startTime contains the time
        guard let targetDate = Calendar.current.combine(date: activity.startDate, with: activity.startTime) else {
            print("Error combining date and time")
            return
        }

        let content = UNMutableNotificationContent()
        content.title = titlle.rawValue.uppercased()
        content.body = "\(activity.activityText)!"
        content.sound = .default

        let triggerDate = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: targetDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)

        let request = UNNotificationRequest(identifier: activity.id.uuidString, content: content, trigger: trigger)

        let center = UNUserNotificationCenter.current()
        center.add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error.localizedDescription)")
            } else {
                print("Notification scheduled for \(targetDate)")
            }
        }
    }
    
}

fileprivate struct SubmitButton: View {
    let color: Color
    let isEditing: Bool
    var enablevibration: Bool = true
    let action: () -> Void
    var body: some View {
        Button {
            if enablevibration {
                triggerVibration(for: .impactOccurred)
            }
            action()
        } label: {
            HStack {
                MidStringView(title: isEditing ? "Update" : "Add", color: getTextColor(for: color))
            }
            .frame(maxWidth: .infinity)
        }
        .customButtonStyle(color: nil, backGroundColor: color)
        
    }
}

fileprivate struct AddButton: View {
    @Binding var createNewActivity: Bool
    var enablevibration: Bool
    var color: Color
    var body: some View {
        Button {
            withAnimation {
                if enablevibration {
                    triggerVibration(for: .impactOccurred)
                }
                
                createNewActivity.toggle()
            }
        } label: {
            SubHeaderTitleView(title: createNewActivity ?  "Cancel" : "Add", color: color)
        }
    }
}

#Preview {
    TodayTasksView()
}
