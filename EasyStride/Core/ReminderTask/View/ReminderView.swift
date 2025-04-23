//
//  ReminderView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 12/17/24.
//

import SwiftUI
import Combine
import SwiftData

/// ReminderView displays, adds, and manages reminder tasks with editing and soft-delete functionality.
struct ReminderView: View {
    // MARK: - Dependencies & Context
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(\.modelContext) private var modelContext: ModelContext
    @Environment(\.presentationMode) var presentationMode
    
    // MARK: - Query Data
    @Query(filter: EasyStride.currentPredicate()) private var currentDay: [EasyStride]
    @Query(filter: ReminderDataModel.returnAllReminders()) private var reminders: [ReminderDataModel]
    @Query(filter: ActivityTaskModel.returnCurrenDayReminder()) private var currentDayActivity: [ActivityTaskModel]
    
    // MARK: - UI State
    @State private var addVModal = AddActivityModelView()
    @State private var path: [TaskFlowRoute] = []
    @State private var viewState: TodayTasksViewState = .idle
    @State private var addActivity = false
    @State private var showAlert = false
    @State private var showRequiredText = false
    @State private var showRoutineRequiredText = false
    @State private var alert: AppAlert?
    @State private var timer: Timer?
    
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
            }
            
            // Redo Button Overlay
            RedoButtonView(viewState: $viewState, timer: $timer) {
                triggerVibration(for: .impactOccurred)
                redoLastAction()
            }
        }
        .reusableAlert($alert)
        .sheet(isPresented: $addActivity, onDismiss: resetInputItem) {
            NavigationStack(path: $path) {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack {
                        CreateNewTaskFieldView(
                            addVModal: addVModal,
                            path: $path,
                            visibleTypes: [.reminder],
                            settingVModel: settingVModel,
                            showRequiredText: showRequiredText,
                            showRoutineRequiredText: showRoutineRequiredText,
                            modelContext: modelContext
                        )
                        .navigationDestination(for: TaskFlowRoute.self) { route in
                            switch route {
                            case .selectCategory:
                                SelectCategoryView(addVModal: addVModal,path: $path, color: settingVModel.selectedAccentColor)
                            case .createNewCategory:
                                SFCategorySelectionView(addVModal: addVModal, modelContext: modelContext)
                            }
                        }
                        Divider()
                        SubmitButton(color: addVModal.color, isEditing: addVModal.isEditing, action: handleAddOrUpdateActivity)
                            .reusableAlert($alert)
                    }
                }
                .padding(.horizontal)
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
        }
        .onDisappear{
            dismissRedoButton()
        }
        .navigationTitle("Reminders")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AddButton(createNewActivity: $addActivity, color: settingVModel.selectedAccentColor)
            }
        }
    }
    
    // MARK: - Filtered Section
    private var filteredIncompleteActivitiesSection: some View {
        Section(header: HeaderTitleView(title: "", bold: true)) {
            ForEach(reminders) { reminder in
                CategoryReminderView(settingVModel: settingVModel, reminder: reminder, modelController: modelContext, mainVModel: mainVModel)
                    .swipeActions {
                        Button(role: .destructive) {
                            withAnimation {
                                triggerVibration(for: .impactOccurred)
                                deleteActivity(reminder)
                            }
                        } label: {
                            SettingSectionIconView(iconName: AppConstants.IconNames.trashCan)
                        }
                        Button {
                            withAnimation {
                                triggerVibration(for: .impactOccurred)
                                editActivity(reminder)
                            }
                        } label: {
                            SettingSectionIconView(iconName: AppConstants.IconNames.edit)
                        }
                    }
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
    
    // MARK: - Logic Functions
    private func handleAddOrUpdateActivity() {
        guard !addVModal.activityString.isEmpty else {
            showRequiredText = true
            return
        }
        if addVModal.isEditing {
            handleEditActivity()
        } else {
            addReminder()
        }
    }
    
    private func handleEditActivity() {
        guard addVModal.redoReminder != nil else {
            alert = AppAlert(title: "No Activity Found", message: "Something went wrong. Try again.", cancelText: "Okay")
            return
        }
        // ✅ Block editing if the reminder is already completed or the selected date is in the past
        guard !isDateOder(firstDate: addVModal.selectedDate) else {
            alert = AppAlert(
                title: "Edit Not Allowed",
                message: "You can only edit reminders that are not completed and scheduled for today or later.",
                cancelText: "Okay"
            )
            return
        }
        
        if Calendar.current.isDateInToday(addVModal.selectedDate) {
            let now = Date()
            let selectedTime = Calendar.current.date(bySettingHour: Calendar.current.component(.hour, from: addVModal.selectedTime),
                                                     minute: Calendar.current.component(.minute, from: addVModal.selectedTime),
                                                     second: 0, of: addVModal.selectedDate) ?? addVModal.selectedDate
            if selectedTime < now {
                alert = AppAlert(title: "Invalid Time", message: "Can't set reminder for past time.", cancelText: "Understood")
                return
            }
        }
        
        editTodayActivity()
    }
    
    private func addReminder() {
        guard !isDateOder(firstDate: addVModal.selectedDate) else {
            alert = AppAlert(title: "Invalid Date", message: "You can't schedule reminders for past dates.", cancelText: "Got it")
            return
        }
        
        if Calendar.current.isDateInToday(addVModal.selectedDate) {
            let now = Date()
            let selectedTime = Calendar.current.date(bySettingHour: Calendar.current.component(.hour, from: addVModal.selectedTime),
                                                     minute: Calendar.current.component(.minute, from: addVModal.selectedTime),
                                                     second: 0, of: addVModal.selectedDate) ?? addVModal.selectedDate
            guard selectedTime >= now else {
                alert = AppAlert(title: "Invalid Time", message: "Please choose a time that hasn’t already passed.", cancelText: "Okay")
                return
            }
        }
        
        let id = UUID()
        let reminder = ReminderDataModel(
            id: id,
            startDate: addVModal.selectedDate,
            time: addVModal.selectedTime,
            text: cleanUpSpacing(from: addVModal.activityString, maxLength: addVModal.maxCharacterLimit),
            status: .pending,
            statusString: "pending",
            colorHex: addVModal.color.toHex() ?? "#FFFFFF",
            icon: "",
            category: addVModal.allSeletedCategories,
            notes: cleanUpSpacing(from: addVModal.notes, maxLength: addVModal.maxCharacterLimit)
        )
        
        let task = ActivityTaskModel(
            id: id,
            name: reminder.activityText,
            colorHex: reminder.colorHex,
            startDate: reminder.startDate,
            startTime: reminder.time ?? Date(),
            complationTime: nil,
            daysOfWeek: nil,
            taskType: .reminder,
            notes: reminder.notes,
            category: reminder.category
        )
        task.reminder = reminder
        modelContext.insert(reminder)
        modelContext.insert(task)
        saveContext(modelContext: modelContext)
        resetInputItem()
    }
    
    private func deleteActivity(_ reminder: ReminderDataModel) {
        addVModal.redoReminder = reminder
        reminder.isDeleted = true
        if let activity = currentDayActivity.first(where: { $0.id == reminder.id }) {
            activity.isDeleted = true
            addVModal.redoActivity = activity
        }
        showRedoButtonWithTimer()
        saveContext(modelContext: modelContext)
    }
    
    private func redoLastAction() {
        withAnimation(.spring()) {
            if let reminder = addVModal.redoReminder {
                reminder.isDeleted = false
            }
            if let activity = addVModal.redoActivity {
                activity.isDeleted = false
            }
            //            viewState = .idle
            //            timer?.invalidate()
            saveContext(modelContext: modelContext)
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
    
    
    private func dismissRedoButton() {
        viewState = .idle
        timer?.invalidate()
        addVModal.redoReminder = nil
        addVModal.redoActivity = nil
    }
    
    private func editTodayActivity() {
        guard let reminder = addVModal.redoReminder else { return }
        
        reminder.activityText = cleanUpSpacing(from: addVModal.activityString, maxLength: addVModal.maxCharacterLimit)
        reminder.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
        reminder.time = addVModal.selectedTime
        reminder.startDate = addVModal.selectedDate
        reminder.notes = cleanUpSpacing(from: addVModal.notes, maxLength: addVModal.maxCharacterLimit)
        reminder.category = addVModal.allSeletedCategories
        
        if let activity = addVModal.redoActivity {
            activity.activityText = reminder.activityText
            activity.colorHex = reminder.colorHex
            activity.startTime = reminder.time ?? Date()
            activity.notes = reminder.notes
            activity.category = reminder.category
            activity.startDate = reminder.startDate
        }
        
        saveContext(modelContext: modelContext)
        resetInputItem()
    }
    
    private func resetInputItem() {
        addVModal.activityString = ""
        addVModal.color = .white
        addVModal.selectedTime = Date()
        addVModal.selectedDate = Date()
        addVModal.selectedDays = []
        addVModal.notes = ""
        addVModal.isEditing = false
        addVModal.redoActivity = nil
        addVModal.redoReminder = nil
        addVModal.allSeletedCategories = []
        showAlert = false
        addActivity = false
    }
    
    private func editActivity(_ reminder: ReminderDataModel) {
        addVModal.isEditing = true
        addActivity = true
        addVModal.activityString = reminder.activityText
        addVModal.color = Color(hex: reminder.colorHex) ?? .gray
        addVModal.selectedTime = reminder.time ?? Date()
        addVModal.notes = reminder.notes ?? ""
        addVModal.selectedDate = reminder.startDate
        addVModal.allSeletedCategories = reminder.category ?? []
        addVModal.redoReminder = reminder
        if let activity = currentDayActivity.first(where: { $0.id == reminder.id }) {
            addVModal.redoActivity = activity
            
        }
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
