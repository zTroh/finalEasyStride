//
//  RepeatedActivityView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//


import SwiftUI
import Combine
import SwiftData

/// RoutinedActivityView displays, adds, and manages routine tasks with editing and soft-delete functionality.
struct RoutinedActivityView: View {
    // MARK: - Environment
    @Environment(\.presentationMode) var presentationMode
    
    // MARK: - SwiftData Queries
    @Query(filter: RoutineDataModel.returnAllRoutines(), sort: [SortDescriptor(\.startDate, order: .reverse)], animation: .spring) private var routines: [RoutineDataModel]
    @Query(filter:  ActivityTaskModel.allCurrentRoutines(), sort: [SortDescriptor(\.startDate, order: .reverse)], animation: .spring) private var currentActivities: [ActivityTaskModel]
    
    // MARK: - Bindings
    @Bindable var mainVModel: MainViewModel
    @Bindable var settingVModel: SettingViewModel
    @Bindable var historyVModel: HistoryViewModel
    
    // MARK: - External Dependencies
    var currentDay: EasyStride?
    var colorScheme: ColorScheme
    var modelContext: ModelContext
    var notificationsEnabled: Bool
    
    // MARK: - UI State
    @State private var addVModal = AddActivityModelView()
    @State private var path: [TaskFlowRoute] = []
    @State private var viewState: TodayTasksViewState = .idle
    @State private var addActivity = false
    @State private var showRequiredText = false
    @State private var showRoutineRequiredText = false
    @State private var alert: AppAlert?
    @State private var timer: Timer?
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                
                if !routines.isEmpty {
                    List {
                        routineslist
                    }
                    .listStyle(.grouped)
                    .scrollContentBackground(.hidden)
                    .contentMargins(.top, AppConstants.Padding.small) // Removes top margin
                    
                } else {
                    ContentUnavailableView(
                        AppConstants.AppMessage.noActivity,
                        systemImage: AppConstants.IconNames.taskComplatedTask,
                        description: Text("You don't have any routine activities yet.")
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
                
                RedoButtonView(settingVModel: settingVModel, colorScheme: colorScheme,viewState: $viewState, timer: $timer) {
                    withAnimation {
                        triggerVibration(for: .impactOccurred)
                        redoLastAction()
                    }
                }
                
            }.navigationTitle("Routines")
            .navigationBarTitleDisplayMode(.inline)
            .customNavigationBarColor(titleColor: UIColor(settingVModel.selectedAccentColor))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    CreateNewActiviteButtonView(createNewActivity: $addActivity, enablevibration: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor)
                }
                    ToolbarItem(placement: .topBarLeading) {
                        SubNavigationCloseButtonView(presentationMode: presentationMode, enableVibration: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor)
                        
                    }
            }
        }
            .reusableAlert($alert)
            
            .onDisappear{
                dismissRedoButton()
            }
            .sheet(isPresented: $addActivity, onDismiss: {
                if addVModal.isEditing {
                    resetInputItem()
                }
            }) {
                NavigationStack(path: $path) {
                    VStack(spacing: 0) {
                        CreateNewTaskFieldView(addVModal: addVModal, path: $path,visibleTypes: [.routine], settingVModel: settingVModel, showRequiredText: showRequiredText, showRoutineRequiredText: showRoutineRequiredText, modelContext: modelContext, colorScheme: colorScheme, weekStart: historyVModel.weekStart)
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
            .navigationTitle("Routines")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    CreateNewActiviteButtonView(createNewActivity: $addActivity, enablevibration: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor)
                }
            }
        }
    
    
    private func handleAddOrUpdateActivity()  {
        guard !addVModal.activityString.isEmpty else {
            showRequiredText = true
            return
        }
        guard !addVModal.selectedDays.isEmpty else {
            showRoutineRequiredText = true
            return
        }
        if addVModal.isEditing {
            handleEditActivity()
        } else {
            addRoutine()
        }
    }
    private func updateOrCreateCurrentDay() {
        guard let _ = currentDay else {
            createNewCurrentDay(activities: currentActivities, modelContext: modelContext) { newEasyDay in
                mainVModel.dayStatus = newEasyDay
            }
            return
        }
        mainVModel.dayStatus?.status = evaluateCompletionStatus(for: currentActivities)
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
        
    }
    
    // MARK: - Handle Edit Activity
    /// Validates whether the routine is eligible for editing based on its current values,
    /// start and end dates, and the selected days of the week.
    /// Prevents invalid changes such as past-end routines or illogical date ranges.
    private func handleEditActivity() {
        // ✅ 1. Ensure a valid routine exists for editing
        guard let routine = addVModal.redoRoutine else {
            alert = AppAlert(
                title: "No Activity Found",
                message: "Something went wrong while loading the routine. Please try again.",
                cancelText: "Okay"
            )
            return
        }
        
        // ✅ 3. Compute the *next valid start date* based on the user's weekday selections and calendar config
        let computedStartDate = nextValidWeekday(
            from: addVModal.selectedDays,
            weekStart: historyVModel.weekStart
        )
        
        // ✅ 4. Validation: Make sure the selected endDate is not *before* the calculated start date
        guard isSameDate(firstDate: addVModal.endDate) || !isDateOlder(addVModal.endDate, than: computedStartDate) else {
            alert = AppAlert(
                title: "Invalid End Date",
                message: "The end date must be the same as or later than the routine’s start date.",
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
        
        // ✅ 5. Validation: Do not allow editing routines that have already ended before today
        let endDateIsInPast = isDateOder(firstDate: addVModal.endDate) // true if it's before today
        let endDateIsNotToday = !isSameDate(firstDate: addVModal.endDate)
        
        guard !(endDateIsInPast && endDateIsNotToday) else {
            alert = AppAlert(
                title: "End Date Passed",
                message: "You can only edit routines that end today or in the future. This routine has already ended.",
                cancelText: "Okay"
                
            )
            return
        }
        
        // ✅ Build a comparable selected days string and check the end date
        let selectedDaysString = addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
        let isTodaySelected = isCurrentWeekDay(weeks: selectedDaysString)
        
        // ✅ Try to find the current activity by ID or fallback to text match
        if let activity = currentActivities.first(where: { $0.id == routine.id }) ??
            currentActivities.first(where: { $0.activityText == routine.activityText }) {
            
            // ❌ Block editing if activity is complete and today isn't a selected day
            if activity.isComplete == .complete, !isTodaySelected {
                alert = AppAlert(
                    title: "Edit Not Allowed",
                    message: "This routine can’t be edited because its settings don’t match today or it’s already completed.",
                    cancelText: "Okay"
                )
                return
            }
        }
        
        // ✅ 6. All validations passed — proceed with update
        
        editTodayActivity()
        updateOrCreateCurrentDay()
    }
    
    /// Adds a new recurring routine and, if its start date is today, creates a linked ActivityTaskModel.
    /// Ensures proper validation, formatting, and saves both models to SwiftData.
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
        
        updateOrCreateCurrentDay()
        // 🧹 Reset form input
        resetInputItem()
    }
    
    
    /// Soft-deletes the given routine and its associated activity (if found), and stores them for potential redo.
    private func deleteRoutine(_ routine: RoutineDataModel) {
        // Store the routine for redo in case the user taps 'Undo'
        addVModal.redoRoutine = routine
        // Try to find the associated ActivityTaskModel by ID first, then fall back to activityText match
        
        // Mark related models as deleted based on task type
        if let allActivities = routine.activityTaskModel {
                for allActivity in allActivities {
                    allActivity.isDeletedString = DeleteRull.isDeleted.rawValue
                    allActivity.isDeleted = true
                    removeNotification(for: allActivity.id)
                }
            }

        routine.isDeleted = true
        routine.isDeletedString = DeleteRull.isDeleted.rawValue
        // Show the redo button and persist changes
        showRedoButtonWithTimer()
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
        updateOrCreateCurrentDay()
    }
    
    /// Finds the ActivityTaskModel that corresponds to the given RoutineDataModel.
    /// It first tries matching by routine ID (if linked properly), then falls back to matching by text.
    /// - Parameter routine: The routine to search for.
    /// - Returns: The matching ActivityTaskModel from `currentActivities`, or nil if not found.
    private func findActivity(_ routine: RoutineDataModel) -> ActivityTaskModel? {
        // Try to find an exact match by ID (if the activity uses the same ID as the routine)
        if let matchByID = currentActivities.first(where: { $0.routine?.id == routine.id }) {
            return matchByID
        }
        
        // Fallback: Try matching by activity text (this is more fragile)
        if let matchByText = currentActivities.first(where: { $0.activityText == routine.activityText }) {
            return matchByText
        }
        
        // No match found
        return nil
    }
    
    private func redoLastAction() {
        withAnimation(.spring()) {
            if let routine = addVModal.redoRoutine {
                routine.isDeleted = false
                routine.isDeletedString = DeleteRull.notDeleted.rawValue
                
                if let allActivities = routine.activityTaskModel {
                    for allActivity in allActivities {
                        allActivity.isDeletedString = DeleteRull.notDeleted.rawValue
                        allActivity.isDeleted = false
                        
                        if notificationsEnabled {
                            scheduleNotification(
                                for: allActivity,
                                titlle: allActivity.taskType ?? .routine
                            )
                        }
                    }
                }
            }
            
            attemptSaveContext(context: modelContext) {  generatedAlert in
                alert = generatedAlert
            }
            dismissRedoButton()
        }
    }
    
    private func dismissRedoButton() {
        viewState = .idle
        timer?.invalidate()
        addVModal.redoRoutine = nil
        addVModal.redoActivity = nil
    }
    
    private func showRedoButtonWithTimer() {
        viewState = .showRedoButton
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 5, repeats: false) { _ in
            withAnimation { dismissRedoButton() }
        }
    }
    
    private func editTodayActivity() {
        guard let routine = addVModal.redoRoutine else { return }
        
        // Compute the next valid start date based on selected days and app config
        let nextStartDate = nextValidWeekday(from: addVModal.selectedDays, weekStart: historyVModel.weekStart)
        let isToday = isSameDate(firstDate: nextStartDate)
        
        let selectedDays = addVModal.selectedDays
        let selectedDaysString = selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
        
        // --- Update the RoutineDataModel ---
        routine.startDate = nextStartDate
        routine.endDate = addVModal.endDate
        routine.selectedDays = addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
        routine.category = addVModal.allSeletedCategories
        routine.notes = cleanUpSpacing(from: addVModal.notes, maxLength: addVModal.maxCharacterLimit)
        routine.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
        routine.time = addVModal.selectedTime
        routine.activityText = cleanUpSpacing(from: addVModal.activityString, maxLength: addVModal.maxCharacterLimit)
        
        if let allActivities = routine.activityTaskModel {
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: Date())
            var generatedDates: [Date] = []
            var offset = 0
            // Only add dates that match selected weekdays, up to the count of activities
            while generatedDates.count < allActivities.count && offset < 14 { // 14 to avoid infinite loop
                guard let date = calendar.date(byAdding: .day, value: offset, to: today) else { offset += 1; continue }
                var weekday = calendar.component(.weekday, from: date)
                if historyVModel.weekStart == .monday { weekday = weekday == 1 ? 7 : weekday - 1 }
                if selectedDays.contains(where: { $0.rawValue == weekday }) {
                    generatedDates.append(date)
                }
                offset += 1
            }
            // Now assign each activity its new date, by index
            for (index, allActivity) in allActivities.enumerated() {
                if generatedDates.indices.contains(index) {
                    allActivity.startDate = generatedDates[index]
                }
                allActivity.endDate = addVModal.endDate
                allActivity.category = addVModal.allSeletedCategories
                allActivity.notes = cleanUpSpacing(from: addVModal.notes, maxLength: addVModal.maxCharacterLimit)
                allActivity.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
                allActivity.daysOfWeek = selectedDaysString
                allActivity.activityText = cleanUpSpacing(from: addVModal.activityString, maxLength: addVModal.maxCharacterLimit)
                allActivity.startTime = addVModal.selectedTime
                
                removeNotification(for: allActivity.id)
                if notificationsEnabled {
                    scheduleNotification(
                        for: allActivity,
                        titlle: allActivity.taskType ?? .routine
                    )
                }
            }
        }
        
        // --- Handle the associated ActivityTaskModel ---
        if let activity = addVModal.redoActivity {
            if !isToday {
                // If the updated routine no longer applies to today, delete the old activity
                modelContext.delete(activity)
                removeNotification(for: activity.id)
            }
        } else if isToday {
            print("Creating new activity for today")
            // If no existing ActivityTaskModel, create one if routine applies to today
            let newActivityTask = ActivityTaskModel(
                id: UUID(),
                name: routine.activityText,
                colorHex: routine.colorHex,
                startDate: Date(),
                startTime: routine.time ?? Date(),
                complationTime: nil,
                daysOfWeek: routine.selectedDays,
                taskType: .routine,
                notes: routine.notes,
                endDate: routine.endDate,
                category: routine.category
            )
            newActivityTask.routine = routine
            modelContext.insert(newActivityTask)
            if notificationsEnabled {
                scheduleNotification(for: newActivityTask, titlle: newActivityTask.taskType ?? .routine)
            }
        }
        
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
        resetInputItem()
    }
    
    
    private func resetInputItem() {
        addVModal.activityString = ""
        addVModal.selectedTime = Date()
        addVModal.selectedDate = Date()
        addVModal.selectedDays = []
        addVModal.notes = ""
        addVModal.isEditing = false
        addVModal.redoActivity = nil
        addVModal.redoRoutine = nil
        showRoutineRequiredText = false
        addVModal.allSeletedCategories = []
        addActivity = false
    }
    
    /// Prepares the AddActivityModelView with data from an existing routine to enable editing.
    /// This sets up all fields and finds the associated ActivityTaskModel if it exists.
    private func editRoutine(_ routine: RoutineDataModel) {
        // Enter editing mode and present the form
        addVModal.isEditing = true
        addActivity = true
        
        // Populate the form with the routine's current values
        addVModal.activityString = routine.activityText
        addVModal.color = Color(hex: routine.colorHex) ?? .gray
        addVModal.selectedTime = routine.time ?? Date()
        addVModal.notes = routine.notes ?? ""
        addVModal.selectedDays = Set(DayOfWeek.from(strings: routine.selectedDays))
        addVModal.endDate = routine.endDate ?? Date()
        addVModal.allSeletedCategories = routine.category ?? []
        
        // Store routine for redo support
        addVModal.redoRoutine = routine
        
        // Attempt to find the associated ActivityTaskModel by ID first, then by name as fallback
        addVModal.redoActivity = currentActivities.first(where: { $0.id == routine.id })
        ?? currentActivities.first(where: { $0.activityText == routine.activityText })
    }
    
}
extension RoutinedActivityView {
    private var routineslist : some View {
        Group {
            ForEach(routines) { routine in
                CategoryRoutineView(settingVModel: settingVModel, routine: routine,activities: currentActivities, currentActivity: findActivity(routine), modelController: modelContext, mainVModel: mainVModel)
                    .swipeActions {
                        Button(role: .destructive) {
                            withAnimation {
                                if settingVModel.inAppHaptics {
                                    triggerVibration(for: .impactOccurred)
                                }
                                deleteRoutine(routine)
                            }
                        } label: {
                            VStack {
                                MainIconView(iconName: AppConstants.IconNames.trashCan)
                                MidStringView(title: "Delete")
                            }
                        }
                        Button {
                            withAnimation {
                                if settingVModel.inAppHaptics {
                                    triggerVibration(for: .impactOccurred)
                                }
                                
                                editRoutine(routine)
                            }
                        } label: {
                            VStack {
                                MainIconView(iconName: AppConstants.IconNames.edit)
                                MidStringView(title: "Edit")
                            }
                        }
                    }
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .listRowInsets(.init(top: AppConstants.Spacing.small, leading: 16, bottom: 0, trailing: 16))
    }
}


#Preview {
    //    RoutinedActivityView()
    //        .environment(RepeatedActivityViewModel())
}



