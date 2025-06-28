//
//  ReminderView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 12/17/24.
//

import SwiftUI
import Combine
import SwiftData

/// ReminderView displays, adds, edits, and soft-deletes reminder-based ActivityTaskModels.
/// All reminder tasks are fetched using a SwiftData query and shown in a list.
/// A redo feature is also included to undo recent deletions.
struct ReminderView: View {
    // MARK: - Dependencies & Context
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true

    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(\.modelContext) private var modelContext: ModelContext
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    // MARK: - SwiftData Queries
    
    /// Fetches EasyStride models for today only (used for background data reference)
    @Query(filter: EasyStride.currentPredicate()) private var currentDay: [EasyStride]
    @Query(filter:  ActivityTaskModel.returnReminders(), sort: [SortDescriptor(\.startDate, order: .reverse)], animation: .spring) private var reminders: [ActivityTaskModel]
    let activities: [ActivityTaskModel]
    // MARK: - UI State
    @State private var addVModal = AddActivityModelView() // Holds all new/edit input values
    @State private var path: [TaskFlowRoute] = []         // For routing inside task creation sheets
    @State private var viewState: TodayTasksViewState = .idle
    
    @State private var addActivity = false                // Controls sheet visibility
    @State private var showAlert = false                  // Controls alert trigger
    @State private var showRequiredText = false           // Shows if name is empty
    @State private var showRoutineRequiredText = false    // Routine selection missing
    @State private var alert: AppAlert?                   // Active alert reference
    @State private var timer: Timer?                      // Used to dismiss redo after timeout
    
    // MARK: - Main View
    var body: some View {
        ZStack(alignment: .bottom) {
                if !reminders.isEmpty {
                    List {
                        filteredIncompleteActivitiesSection
                    }
                    .listStyle(.grouped)
                } else {
                    ContentUnavailableView(
                        AppConstants.AppMessage.noActivity,
                        systemImage: AppConstants.IconNames.taskComplatedTask,
                        description: Text("You don't have any reminder activities yet.")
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
                
            
            // Redo button overlay — only shown when a deletion happens
            RedoButtonView(viewState: $viewState, timer: $timer) {
                withAnimation {
                    triggerVibration(for: .impactOccurred)
                    redoLastAction()
                }
            }
        }
        .reusableAlert($alert)
        
        // Sheet for creating or editing reminders
        .sheet(isPresented: $addActivity, onDismiss: {
            if addVModal.isEditing {
                resetInputItem()
            }
        }) {
            NavigationStack(path: $path) {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack {
                        // Input field UI
                        CreateNewTaskFieldView(
                            addVModal: addVModal,
                            path: $path,
                            visibleTypes: [.reminder],
                            settingVModel: settingVModel,
                            showRequiredText: showRequiredText,
                            showRoutineRequiredText: showRoutineRequiredText,
                            modelContext: modelContext
                        )
                        
                        Divider()
                        
                        // Submit button: Add or Update
                        SubmitButton(color: addVModal.color, isEditing: addVModal.isEditing, enableVibration: settingVModel.inAppHaptics, action: handleAddOrUpdateActivity)
                            .reusableAlert($alert)
                    }
                }
                .padding(.horizontal)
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
        
        .onDisappear { dismissRedoButton() }
        .navigationTitle("Reminders")
        .navigationBarTitleDisplayMode(.inline)
        
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AddButton(createNewActivity: $addActivity, color: settingVModel.selectedAccentColor, enableVibration: settingVModel.inAppHaptics)
            }
        }
    }
    
    // MARK: - Reminder List Section
    
    private var filteredIncompleteActivitiesSection: some View {
        Section(header: HeaderTitleView(title: "", bold: true)) {
            ForEach(reminders) { reminder in
                CategoryReminderView(settingVModel: settingVModel, reminder: reminder, activities: activities, modelController: modelContext, mainVModel: mainVModel)
                    .swipeActions {
                        // Delete reminder
                        Button(role: .destructive) {
                            withAnimation {
                                if settingVModel.inAppHaptics {
                                    triggerVibration(for: .impactOccurred)
                                }
                                deleteActivity(reminder)
                            }
                        } label: {
                            MainIconView(iconName: AppConstants.IconNames.trashCan)
                        }
                        
                        // Edit reminder
                        Button {
                            withAnimation {
                                if settingVModel.inAppHaptics {
                                    triggerVibration(for: .impactOccurred)
                                }
                                editActivity(reminder)
                            }
                        } label: {
                            MainIconView(iconName: AppConstants.IconNames.edit)
                        }
                    }
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
    
    // MARK: - Action Handlers
    
    private func handleAddOrUpdateActivity()  {
        guard !addVModal.activityString.isEmpty else {
            showRequiredText = true
            return
        }
        addVModal.isEditing ? handleEditActivity() : addReminder()
    }
    
    /// Handles the editing logic for an existing reminder activity.
    private func handleEditActivity() {
        // ✅ Step 1: Ensure there's an existing reminder to edit
        guard let activity = addVModal.redoActivity else {
            alert = AppAlert(
                title: "No Reminder Found",
                message: "We couldn't locate the reminder you're trying to edit. Please try again.",
                cancelText: "Okay"
            )
            return
        }

        // ✅ Step 2: Disallow editing if the selected date is in the past
        if isDateOder(firstDate: addVModal.selectedDate) {
            alert = AppAlert(
                title: "Invalid Date",
                message: "You can't set a reminder for a past date. Please choose today or a future date.",
                cancelText: "Got it"
            )
            return
        }

        // ✅ Step 3: If the selected date is today, ensure the time is not in the past
        guard validateTodayTime(selectedDate: addVModal.selectedDate, selectedTime: addVModal.selectedTime) else {
            return // `validateTodayTime` handles its own alert
        }

        // ✅ Step 4: Prevent editing if the original activity is already outdated or completed
        let isActivityInPast = isDateOder(firstDate: activity.startDate)
        let isCompletionStatusLocked = activity.isCompleteString

        
        
        if isActivityInPast && isCompletionStatusLocked {
            alert = AppAlert(
                title: "Reminder Locked",
                message: "This reminder has already passed or was marked complete. Editing is not allowed.",
                cancelText: "Okay"
            )
            return
        }


        // ✅ All validations passed – proceed to edit
        editTodayActivity()
    }

    
    // MARK: - Add Reminder Logic
    
    private func addReminder() {
        guard !isDateOder(firstDate: addVModal.selectedDate) else {
            alert = AppAlert(title: "Invalid Date", message: "You can't schedule reminders for past dates.", cancelText: "Got it")
            return
        }
        guard validateTodayTime(selectedDate: addVModal.selectedDate, selectedTime: addVModal.selectedTime) else {
            return
        }
        
        let newReminder = ActivityTaskModel(
            id: UUID(),
            name: cleanUpSpacing(from: addVModal.activityString, maxLength: addVModal.maxCharacterLimit),
            colorHex: addVModal.color.toHex() ?? "#FFFFFF",
            startDate: addVModal.selectedDate,
            startTime: addVModal.selectedTime,
            complationTime: nil,
            daysOfWeek: nil,
            taskType: .reminder,
            notes: cleanUpSpacing(from: addVModal.notes, maxLength: addVModal.maxCharacterLimit),
            category: addVModal.allSeletedCategories,
            isReminder: true
        )
        
        modelContext.insert(newReminder)
        if notificationsEnabled {
            scheduleNotification(for: newReminder, titlle: newReminder.taskType ?? .routine)
        }
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }

        resetInputItem()
    }
    
    // MARK: - Delete / Redo Logic
    
    private func deleteActivity(_ reminder: ActivityTaskModel) {
        addVModal.redoActivity = reminder
        reminder.isDeleted = true
        reminder.isDeletedString = DeleteRull.isDeleted.rawValue
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [reminder.id.uuidString])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [reminder.id.uuidString])
        showRedoButtonWithTimer()
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }
    
    private func redoLastAction() {
        withAnimation(.spring()) {
            if let activity = addVModal.redoActivity {
                activity.isDeleted = false
                activity.isDeletedString = DeleteRull.notDeleted.rawValue
                if notificationsEnabled {
                    scheduleNotification(for: activity, titlle: activity.taskType ?? .routine)
                }
            }
            attemptSaveContext(context: modelContext) {  generatedAlert in
                alert = generatedAlert
            }
            dismissRedoButton()
        }
    }
    
    private func showRedoButtonWithTimer() {
        viewState = .showRedoButton
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 5, repeats: false) { _ in
            withAnimation { dismissRedoButton() }
        }
    }
    
    private func dismissRedoButton() {
        viewState = .idle
        timer?.invalidate()
        addVModal.redoActivity = nil
    }
    
    // MARK: - Update Activity (Edit Mode)
    
    private func editTodayActivity() {
        guard let reminder = addVModal.redoActivity else { return }
        
        // Reset status if user changed the due date
        if !isDateOder(firstDate: addVModal.selectedDate) && !isSameDate(firstDate: addVModal.selectedDate) {
            reminder.isCompleteString = false
            reminder.isComplete = .pending
        }
        
        reminder.activityText = cleanUpSpacing(from: addVModal.activityString, maxLength: addVModal.maxCharacterLimit)
        reminder.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
        reminder.startTime = addVModal.selectedTime
        reminder.startDate = addVModal.selectedDate
        reminder.notes = cleanUpSpacing(from: addVModal.notes, maxLength: addVModal.maxCharacterLimit)
        reminder.category = addVModal.allSeletedCategories
        if notificationsEnabled {
            scheduleNotification(for: reminder, titlle: reminder.taskType ?? .routine)
        }
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
        resetInputItem()
    }
    
    // MARK: - Reset Form State
    
    private func resetInputItem() {
        addVModal = AddActivityModelView() // fully reset input model
        showAlert = false
        addActivity = false
    }
    
    // MARK: - Trigger Edit
    
    private func editActivity(_ reminder: ActivityTaskModel) {
        addVModal.isEditing = true
        addActivity = true
        addVModal.activityString = reminder.activityText
        addVModal.color = Color(hex: reminder.colorHex) ?? .gray
        addVModal.selectedTime = reminder.startTime
        addVModal.notes = reminder.notes ?? ""
        addVModal.selectedDate = reminder.startDate
        addVModal.allSeletedCategories = reminder.category ?? []
        addVModal.redoActivity = reminder
    }
}

// MARK: - Time Validation (Prevent setting reminders for earlier times today)
extension ReminderView {
    private func validateTodayTime(selectedDate: Date, selectedTime: Date) -> Bool {
        if Calendar.current.isDateInToday(selectedDate) {
            let now = Date()
            let selectedDateTime = Calendar.current.date(
                bySettingHour: Calendar.current.component(.hour, from: selectedTime),
                minute: Calendar.current.component(.minute, from: selectedTime),
                second: 0,
                of: selectedDate
            ) ?? selectedDate
            
            if selectedDateTime < now {
                alert = AppAlert(
                    title: "Invalid Time",
                    message: "You can't set a reminder for a time that has already passed today.",
                    cancelText: "Understood"
                )
                return false
            }
        }
        return true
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
    // MARK: - Background Data Fetch
    /// Fetches all reminders in the background from SwiftData

fileprivate struct SubmitButton: View {
    let color: Color
    let isEditing: Bool
    var enableVibration: Bool
    let action: () -> Void
    var body: some View {
        Button {
            if enableVibration {
                triggerVibration(for: .impactOccurred)
            }
            action()
        } label: {
            HStack {
                MainIconView(iconName: AppConstants.IconNames.squareAndRrrow,color: getTextColor(for: color))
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
    var enableVibration: Bool
    var body: some View {
        Button {
            withAnimation {
                if enableVibration {
                    triggerVibration(for: .impactOccurred)
                }
                createNewActivity.toggle()
            }
        } label: {
            SubHeaderTitleView(title: createNewActivity ?  "Cancel" : "Add", color: color)
        }
    }
}
