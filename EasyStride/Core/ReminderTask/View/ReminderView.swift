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
    @Query(filter: ActivityTaskModel.returnReminders()) private var reminders: [ActivityTaskModel]
     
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
        guard addVModal.redoActivity != nil else {
            alert = AppAlert(title: "No Activity Found", message: "Something went wrong. Try again.", cancelText: "Okay")
            return
        }
        guard !isDateOder(firstDate: addVModal.selectedDate) else {
            alert = AppAlert(
                title: "Edit Not Allowed",
                message: "You cant set date in the past",
                cancelText: "Okay"
            )
            return
        }
        guard validateTodayTime(selectedDate: addVModal.selectedDate, selectedTime: addVModal.selectedTime) else {
            return
        }
        editTodayActivity()
    }
    
    private func addReminder() {
        guard !isDateOder(firstDate: addVModal.selectedDate) else {
            alert = AppAlert(title: "Invalid Date", message: "You can't schedule reminders for past dates.", cancelText: "Got it")
            return
        }
        guard validateTodayTime(selectedDate: addVModal.selectedDate, selectedTime: addVModal.selectedTime) else {
            return
        }

        // ✅ 3. Prepare shared values
        let cleanedTitle = cleanUpSpacing(from: addVModal.activityString, maxLength: addVModal.maxCharacterLimit)
        let cleanedNotes = cleanUpSpacing(from: addVModal.notes, maxLength: addVModal.maxCharacterLimit)
        let hexColor = addVModal.color.toHex() ?? "#FFFFFF"
        let generatedID = UUID()
        
        // ✅ 5. Create associated ActivityTaskModel
        let reminder = ActivityTaskModel(
            id: generatedID,
            name: cleanedTitle,
            colorHex: hexColor,
            startDate: addVModal.selectedDate,
            startTime: addVModal.selectedTime,
            complationTime: nil,
            daysOfWeek: nil,
            taskType: .reminder,
            notes: cleanedNotes,
            category: addVModal.allSeletedCategories
        )

        modelContext.insert(reminder)
        saveContext(modelContext: modelContext)
        resetInputItem()
    }
    
    private func deleteActivity(_ reminder: ActivityTaskModel) {
        addVModal.redoActivity = reminder
        reminder.isDeleted = true
        showRedoButtonWithTimer()
        saveContext(modelContext: modelContext)
    }
    
    private func redoLastAction() {
        withAnimation(.spring()) {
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
        addVModal.redoActivity = nil
    }
    
    private func editTodayActivity() {
        guard let reminder = addVModal.redoActivity else { return }
        if !isDateOder(firstDate: addVModal.selectedDate) && !isSameDate(firstDate: addVModal.selectedDate) {
            reminder.isCompleteString = false
            reminder.isComplete = .pending
            print("is this working")
        }
        
        reminder.activityText = cleanUpSpacing(from: addVModal.activityString, maxLength: addVModal.maxCharacterLimit)
        reminder.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
        reminder.startTime = addVModal.selectedTime
        reminder.startDate = addVModal.selectedDate
        reminder.notes = cleanUpSpacing(from: addVModal.notes, maxLength: addVModal.maxCharacterLimit)
        reminder.category = addVModal.allSeletedCategories
                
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
        addVModal.allSeletedCategories = []
        showAlert = false
        addActivity = false
    }
    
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
extension ReminderView {
    /// Validates that the selected date and time are not in the past (for today only).
    /// Returns `true` if valid, `false` if invalid (and shows alert).
    private func validateTodayTime(selectedDate: Date, selectedTime: Date) -> Bool {
        if Calendar.current.isDateInToday(selectedDate) {
            let now = Date()

            // Combine selectedDate and selectedTime into one Date object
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
