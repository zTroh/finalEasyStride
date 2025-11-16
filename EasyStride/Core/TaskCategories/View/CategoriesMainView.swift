//
//  CategoriesMainView.swift
//  EasyStride
//
//  Created by Zlanny on 4/21/25.
//
import SwiftUI
import SwiftData

/// Displays all the activities (reminders, routines, spontaneous) associated with a category,
/// and allows user to remove the category from each item or restore it via an undo action.
struct CategoriesMainView: View {
    
    // MARK: - Environment
    @Environment(\.presentationMode) var presentationMode
    
    // MARK: - Query
    @Query(filter: ActivityTaskModel.allCurrentActivityiesWithSpontaneous()) private var activities: [ActivityTaskModel]
    
    // MARK: - Bindings
    @Bindable var mainVModel: MainViewModel
    @Bindable var settingVModel: SettingViewModel
    @Bindable var historyVModel: HistoryViewModel
    @Bindable var category: CategoryModel                             // The category being viewed
    
    // MARK: - Properties
    var currentDay: EasyStride?
    var colorScheme: ColorScheme
    var modelContext: ModelContext
    var notificationsEnabled: Bool
    
    // MARK: - State for Activities Grouped by Type
    
    @State private var addVModal = AddActivityModelView()
    @State private var reminders: [ActivityTaskModel] = []
    @State private var spontaneous: [ActivityTaskModel] = []
    @State private var routines: [RoutineDataModel] = []
    @State private var addActivity = false
    @State private var showRequiredText = false
    @State private var showRoutineRequiredText = false
    @State private var showAlert = false
    @State private var path: [TaskFlowRoute] = []
    
    // MARK: - Undo System State
    
    @State private var viewState: TodayTasksViewState = .idle         // Tracks whether redo button should show
    @State private var redoItem: ActivityTaskModel? = nil             // Stores the last item removed
    @State private var redoTimer: Timer? = nil                        // Timer to auto-hide redo after timeout
    @State private var alert: AppAlert?
    
    // MARK: - Passed-in Category
    

    
    // MARK: - View Body
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                List {
                    remindersView
                    routinesView
                    spontaneousView
                    emptyState
                    footer
                }
                .listStyle(.grouped)
                .scrollContentBackground(.hidden)
                .contentMargins(.top, AppConstants.Padding.small) // Removes top margin
                
                // Redo (Undo) Button
                RedoButtonView(settingVModel: settingVModel, colorScheme: colorScheme,viewState: $viewState, timer: $redoTimer) {
                    if settingVModel.inAppHaptics {
                        triggerVibration(for: .impactOccurred)
                    }
                    undoDelete()
                }
            }
            .navigationTitle(category.name)
            .navigationBarTitleDisplayMode(.inline)
            .customNavigationBarColor(titleColor: UIColor(settingVModel.selectedAccentColor))
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    SubNavigationCloseButtonView(presentationMode: presentationMode, enableVibration: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor)
                    
                }
            }
            // Sheet for creating or editing reminders
            .sheet(isPresented: $addActivity, onDismiss: {
                if addVModal.isEditing {
                    resetInputItem()
                }
            }) {
                NavigationStack(path: $path) {
                        VStack {
                            // Input field UI
                            CreateNewTaskFieldView(addVModal: addVModal, path: $path, settingVModel: settingVModel, showRequiredText: showRequiredText, showRoutineRequiredText: showRoutineRequiredText, modelContext: modelContext, colorScheme: colorScheme)
                                .onAppear {
                                    if !addVModal.allSeletedCategories.contains(where: { $0.id == category.id }) {
                                        addVModal.allSeletedCategories.append(category)
                                    }
                                }
                            // Submit button: Add or Update
                            SubmitNewActivityButtonView(color: addVModal.color, isEditing: addVModal.isEditing, enablevibration: settingVModel.inAppHaptics, action: handleAddOrUpdateActivity)
                                .reusableAlert($alert)
                                .padding([.bottom, .horizontal])
                        }
                    .navigationDestination(for: TaskFlowRoute.self) { route in
                        switch route {
                        case .selectCategory:
                            SelectCategoryView(settingVModel: settingVModel, addVModal: addVModal, path: $path, enableVibration: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor)
                        case .createNewCategory:
                            SFCategorySelectionView(addVModal: addVModal, modelContext: modelContext)
                        }
                    }
                }
                .accentColor(settingVModel.selectedAccentColor)
                .presentationDetents([.large])
            }
            .onAppear {
                // Load the activities associated with the category
                getRoutines()
                getSpontaneousTasks()
                getReminders()
            }
            .toolbar {
                // Shows category icon and name in the center of navigation bar
                ToolbarItem(placement: .principal) {
                    HStack(spacing: AppConstants.Spacing.small) {
                        Image(systemName: category.icon)
                            .resizable()
                            .frame(width: 20, height: 20)
                        Text(category.name)
                            .font(.headline)
                    }
                    .foregroundStyle(settingVModel.selectedAccentColor)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    CreateNewActiviteButtonView(createNewActivity: $addActivity, enablevibration: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor)
                }
            }
        }
    }
}

// MARK: - UI Sections
extension CategoriesMainView {
    @ViewBuilder
    private var footer: some View {
        if let cat = category.notes, !cat.isEmpty {
            VStack(alignment: .leading) {
                Divider()
                ActivityMainTextView(title: cat, color: settingVModel.selectedAccentColor)
                
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(.init(top: AppConstants.Spacing.small, leading: 16, bottom: 0, trailing: 16))
        }
    }
    /// View section for spontaneous tasks
    private var spontaneousView: some View {
        Group {
            if !spontaneous.isEmpty {
                HeaderTextView(title: "Spontaneous", bold: true)
                ForEach(spontaneous, id: \.self) { task in
                    CategoryComplatedCellView(settingVModel: settingVModel, activity: task)
                        .padding(.bottom, AppConstants.Spacing.small)
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                if settingVModel.inAppHaptics {
                                    triggerVibration(for: .impactOccurred)
                                }
                                deleteSpontaneous(task)
                            } label: {
                                VStack(alignment: .leading) {
                                    MainIconView(iconName: AppConstants.IconNames.minus)
                                    DefaultTextView(title: "remove")
                                }
                            }
                        }
                }
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .listRowInsets(.init(top: AppConstants.Spacing.small, leading: 16, bottom: 0, trailing: 16))
    }
    
    /// View section for reminder tasks
    private var remindersView: some View {
        Group {
            if !reminders.isEmpty {
                HeaderTextView(title: "Reminders", bold: true)
                ForEach(reminders, id: \.self) { reminder in
                    CategoryReminderView(
                        settingVModel: settingVModel,
                        reminder: reminder,activities: activities,
                        modelController: modelContext,
                        mainVModel: mainVModel
                    )
                    .padding(.bottom, AppConstants.Spacing.small)
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            if settingVModel.inAppHaptics {
                                triggerVibration(for: .impactOccurred)
                            }
                            deleteSpontaneous(reminder)
                        } label: {
                            VStack(alignment: .leading) {
                                MainIconView(iconName: AppConstants.IconNames.minus)
                                DefaultTextView(title: "remove")
                            }
                        }
                    }
                }
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .listRowInsets(.init(top: AppConstants.Spacing.small, leading: 16, bottom: 0, trailing: 16))
    }
    
    /// View section for routines
    private var routinesView: some View {
        Group {
            if !routines.isEmpty {
                HeaderTextView(title: "Routines", bold: true)
                ForEach(routines, id: \.self) { routine in
                    CategoryRoutineView(
                        settingVModel: settingVModel,
                        routine: routine, activities: activities, currentActivity: findActivity(routine),
                        modelController: modelContext,
                        mainVModel: mainVModel
                    )
                    .padding(.bottom, AppConstants.Spacing.small)
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            if settingVModel.inAppHaptics {
                                triggerVibration(for: .impactOccurred)
                            }
                            deleteRoutine(routine)
                        } label: {
                            VStack(alignment: .leading) {
                                MainIconView(iconName: AppConstants.IconNames.minus)
                                DefaultTextView(title: "remove")
                            }
                        }
                    }
                }
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .listRowInsets(.init(top: AppConstants.Spacing.small, leading: 16, bottom: 0, trailing: 16))
    }
    
    /// Empty view shown when no activities exist
    private var emptyState: some View {
        Group {
            if reminders.isEmpty && routines.isEmpty && spontaneous.isEmpty {
                ContentUnavailableView("No Activities Found",
                                       systemImage: "calendar.badge.exclamationmark",
                                       description: Text("This category has no active tasks."))
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .listRowInsets(.init(top: AppConstants.Spacing.small, leading: 16, bottom: 0, trailing: 16))
    }
}

// MARK: - Data Loading
extension CategoriesMainView {
    /// Loads routines related to this category
    private func getRoutines() {
        routines = category.routins?.filter  { $0.isDeletedString == DeleteRull.notDeleted.rawValue } ?? []
    }
    /// Finds the activity task associated with a routine that matches today's date.
    /// - Parameter routine: The routine to search within.
    /// - Returns: The first ActivityTaskModel with a start date matching today, or `nil` if none found.
    private func findActivity(_ routine: RoutineDataModel) -> ActivityTaskModel? {
        // Safely unwrap the activityTaskModel array and search for one that matches today's date.
        return routine.activityTaskModel?.first { isSameDate(firstDate: $0.startDate) }
    }
    
    
    /// Loads reminders related to this category
    private func getReminders() {
        reminders = category.activityTask?.filter { $0.isReminder && $0.isDeletedString == DeleteRull.notDeleted.rawValue } ?? []
    }
    
    /// Loads spontaneous tasks related to this category
    private func getSpontaneousTasks() {
        spontaneous = category.activityTask?.filter { $0.regular && $0.isDeletedString == DeleteRull.notDeleted.rawValue} ?? []
    }
}

// MARK: - Deletion + Undo
extension CategoriesMainView {
    /// Deletes category reference from a routine and removes it from view if no more link
    private func deleteRoutine(_ routine: RoutineDataModel) {
        ModelCategoryUtils.removeCategory(from: routine, category: category)
        
        // If routine is no longer linked to this category, remove from UI
        if !(routine.category?.contains(where: { $0.id == category.id }) ?? false) {
            routines.removeAll { $0.id == routine.id }
        }
        
        // Set redo context and show undo
        redoItem = routine.activityTaskModel?.first
        showRedoTimer()
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }
    
    /// Deletes category reference from a spontaneous/reminder task
    private func deleteSpontaneous(_ task: ActivityTaskModel) {
        // Remove the selected category from the task
        ModelCategoryUtils.removeCategory(from: task, category: category)
        
        // ✅ Refresh both lists manually to remove the task if it no longer has this category
        spontaneous = spontaneous.filter { $0.category?.contains(where: { $0.id == category.id }) == true }
        reminders = reminders.filter { $0.category?.contains(where: { $0.id == category.id }) == true }
        
        // Store the task for undo
        redoItem = task
        showRedoTimer()
        
        // Save changes
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }
    
    
    /// Undoes the last deletion by re-adding the category
    private func undoDelete() {
        withAnimation(.spring()) {
            guard let redo = redoItem else { return }
            
            // Restore category to task
            if redo.category == nil {
                redo.category = [category]
            } else if !(redo.category?.contains(where: { $0.id == category.id }) ?? false) {
                redo.category?.append(category)
            }
            
            // Restore category to related routine
            if let routine = redo.routine {
                if routine.category == nil {
                    routine.category = [category]
                } else if !(routine.category?.contains(where: { $0.id == category.id }) ?? false) {
                    routine.category?.append(category)
                }
                
                // Re-insert routine into local list
                if !(routines.contains(where: { $0.id == routine.id })) {
                    routines.append(routine)
                }
            }
            
            if redo.isReminder && !(reminders.contains(where: { $0.id == redo.id })) {
                reminders.append(redo)
            }
            
            if redo.regular && !(spontaneous.contains(where: { $0.id == redo.id })) {
                spontaneous.append(redo)
            }
            
            
            // Save and cleanup
            attemptSaveContext(context: modelContext) {  generatedAlert in
                alert = generatedAlert
            }
            redoItem = nil
            viewState = .idle
            redoTimer?.invalidate()
        }
    }
    
    /// Starts the redo (undo) button timer
    private func showRedoTimer() {
        viewState = .showRedoButton
        redoTimer?.invalidate()
        
        // Hide redo after 5 seconds
        redoTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: false) { _ in
            withAnimation {
                viewState = .idle
                redoItem = nil
            }
        }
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
		addVModal.counter = 0
		addVModal.counterName = ""

        // Reset validation flags
        showRoutineRequiredText = false
        
        // Reset modal editing state
        resetModalState()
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
		let counterName = cleanUpSpacing(
			from: addVModal.counterName ?? "",
			maxLength: addVModal.maxCounterLimit
		)
		let counter = addVModal.counter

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
			counter: counter,
			counterName: counterName,
            category: addVModal.allSeletedCategories,
            isReminder: true
        )
        // ✅ 6. Insert into model context and save
        modelContext.insert(newActivityTask)
        
        if notificationsEnabled {
			scheduleNotification(
				for: newActivityTask,
				title: newActivityTask.taskType ?? .routine
			)
        }
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
        
        
        getReminders()
        updateOrCreateCurrentDay()
        // ✅ 7. Reset state
        resetInputItem()
    }
    // MARK: - Add or Update Routine
    /// Creates and inserts a recurring routine task along with its linked `RoutineDataModel`.
    /// Validates required fields and ensures the end date is appropriate before saving.
    private func addRoutine() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date()) // Get today at midnight
        
        // 🧼 Clean and prepare form input
        let cleanedTitle = cleanUpSpacing(from: addVModal.activityString, maxLength: addVModal.maxCharacterLimit)
        let cleanedNotes = cleanUpSpacing(from: addVModal.notes, maxLength: addVModal.maxCharacterLimit)
        let hexColor = addVModal.color.toHex() ?? "#FFFFFF"
        let selectedDays = addVModal.selectedDays
        let selectedDaysString = selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
        //        let selectedDaysString = addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
        // 🔍 Find the first valid weekday match (needed for date validation)
        let firstValidStart = nextValidWeekday(from: selectedDays, weekStart: settingVModel.weekStart)
		let counterName = cleanUpSpacing(
			from: addVModal.counterName ?? "",
			maxLength: addVModal.maxCounterLimit
		)
		let counter = addVModal.counter
        // ❌ Reject if the end date is earlier than the first matching weekday
        guard isSameDate(firstDate: addVModal.endDate) || !isDateOlder(addVModal.endDate, than: firstValidStart) else {
            alert = AppAlert(
                title: "Invalid End Date",
                message: "Please choose an end date that comes on or after the current date.",
                cancelText: "Okay"
            )
            return
        }
        
        
        // 🕒 Check if endDate is today and the selected time has already passed
        if isSameDate(firstDate: addVModal.endDate), hasTimePassed(addVModal.selectedTime) {
            alert = AppAlert(
                title: "Time Already Passed",
                message: "The selected time for today has already passed. Please choose a future time.",
                cancelText: "Okay"
            )
            return
        }
        // ✅ Condition B: Allow editing if today is a selected day for a completed routine
        let isTodaySelected = isCurrentWeekDay(weeks: selectedDaysString)
        
        // 🕒 Check if
        if isSameDate(firstDate: addVModal.endDate), !isTodaySelected {
            alert = AppAlert(
                title: "Invalid end date",
                message: "You can only edit a routine that has today as one of its assigned days.",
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
            notes: cleanedNotes,
			counter: counter,
			counterName: counterName
        )
        modelContext.insert(newRoutine)
        
        // 🗓 Create 7 ActivityTaskModels for the week
        for offset in 0..<7 {
            // 🔁 Get each day of the next 7 days starting from today
            guard let date = calendar.date(byAdding: .day, value: offset, to: today) else { continue }
            
            // 🧠 Get the weekday component of the date (1 = Sunday, 2 = Monday, ..., 7 = Saturday)
			let weekday = calendar.component(.weekday, from: date)
            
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
				counter: counter,
				counterName: counterName,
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
				scheduleNotification(
					for: newTask,
					title: newTask.taskType ?? .routine
				)
            }
        }
        
        // 💾 Save all changes
        attemptSaveContext(context: modelContext) { generatedAlert in
            alert = generatedAlert
        }
        
        getRoutines()
        updateOrCreateCurrentDay()
        // ✅ 5. Reset form and state after add or update
        resetInputItem()
    }
    
    private func updateOrCreateCurrentDay() {
		let userDefaults = UserDefaults.standard
		let currentDate = Date()
		let calendar = Calendar.current

		if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
		   calendar.isDate(lastSavedDate, inSameDayAs: currentDate) && currentDay != nil {
			let status = evaluateCompletionStatus(for: activities)
			mainVModel.dayStatus?.status = status
			mainVModel.dayStatus?.stateString = status == .none ? "None" : status.rawValue.capitalized

		} else {
			createNewCurrentDay(activities: activities, modelContext: modelContext) { newEasyDay in
				mainVModel.dayStatus = newEasyDay
			}
		}
		attemptSaveContext(context: modelContext) {  generatedAlert in
			alert = generatedAlert
		}
    }

    // MARK: - Add or Update Today Activity
    /// Creates and inserts a one-time task marked as completed for today.
    /// This is typically used for quick, spontaneous entries that are already done.
    private func addTodayActivity() {
        // Prevent adding a task with an empty title
        guard !addVModal.activityString.isEmpty else { return }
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
			guard selectedDateTime <= now else {
				alert = AppAlert(
					title: "Invalid Time",
					message: "You can't set a spontaneous task for a time that is in the future",
					cancelText: "Understood"
				)
				return
			}}
		let counterName = cleanUpSpacing(
			from: addVModal.counterName ?? "",
			maxLength: addVModal.maxCounterLimit
		)
		let counter = addVModal.counter
        let newActivity = ActivityTaskModel(id:  UUID(), name: cleanUpSpacing(from: addVModal.activityString, maxLength: addVModal.maxCharacterLimit), colorHex: addVModal.color.toHex() ?? "#FFFFFF", startDate: Date(), startTime: Date(), complationTime: Date(), taskType: .today,notes: cleanUpSpacing(from: addVModal.notes, maxLength: addVModal.maxCharacterLimit),
											counter: counter,
					counterName: counterName,isComplete: .complete,isCompleteString: true, regular: true, category: addVModal.allSeletedCategories)
		newActivity.counterAmount = counter ?? 0
        modelContext.insert(newActivity)

        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
        
        getSpontaneousTasks()
		updateOrCreateCurrentDay()
        // ✅ 5. Reset form and state after add or update
        resetInputItem()
    }
}

// ModelCategoryUtils.swift
// Utility struct for removing a specific CategoryModel from associated routines or activities.

struct ModelCategoryUtils {
    
    /// Removes the specified category from the given routine and its associated activity task, if any.
    ///
    /// - Parameters:
    ///   - routine: The `RoutineDataModel` from which the category should be removed.
    ///   - category: The `CategoryModel` to be removed.
    static func removeCategory(from routine: RoutineDataModel, category: CategoryModel) {
        // Remove the category from the routine's category array
        if var routineCategories = routine.category {
            routineCategories.removeAll { $0.id == category.id }
            routine.category = routineCategories
        }
        
        // If the routine is linked to an activity task (via 1st item in the array), update that task too
        if let activity = routine.activityTaskModel?.first {
            // Remove the category from the activity task's category array
            if var activityCategories = activity.category {
                activityCategories.removeAll { $0.id == category.id }
                activity.category = activityCategories
            }
        }
    }
    
    /// Removes the specified category from the given activity task.
    ///
    /// - Parameters:
    ///   - task: The `ActivityTaskModel` from which the category should be removed.
    ///   - category: The `CategoryModel` to be removed.
    static func removeCategory(from task: ActivityTaskModel, category: CategoryModel) {
        // Remove the category from the task's category array
        if var taskCategories = task.category {
            taskCategories.removeAll { $0.id == category.id }
            task.category = taskCategories
        }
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
            SubHeaderTextView(title: createNewActivity ?  "Cancel" : "Add", color: color)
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
                DefaultTextView(title: isEditing ? "Update" : "Add", color: getTextColor(for: color))
            }
            .frame(maxWidth: .infinity)
        }
        .customButtonStyle(color: nil, backGroundColor: color)
        
    }
}

