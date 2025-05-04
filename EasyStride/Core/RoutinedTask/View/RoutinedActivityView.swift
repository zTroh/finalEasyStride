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
    // MARK: - Dependencies & Context
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(\..modelContext) private var modelContext: ModelContext
    
    // MARK: - Query Data
    @Query(filter: RoutineDataModel.returnAllRoutines(), sort: [SortDescriptor(\.startDate, order: .reverse)], animation: .spring) private var routines: [RoutineDataModel]
    @Query(filter:  ActivityTaskModel.allCurrentRoutines(), sort: [SortDescriptor(\.startDate, order: .reverse)], animation: .spring) private var currenActivity: [ActivityTaskModel]
    
    // MARK: - UI State
    @State private var addVModal = AddActivityModelView()
    @State private var historyVModel = HistoryViewModel()
    @State private var path: [TaskFlowRoute] = []
    @State private var viewState: TodayTasksViewState = .idle
    @State private var addActivity = false
    @State private var showRequiredText = false
    @State private var showRoutineRequiredText = false
    @State private var alert: AppAlert?
    @State private var timer: Timer?
    
    var body: some View {
        ZStack(alignment: .bottom) {
            
            if !routines.isEmpty {
                List {
                    Section(header: HeaderTitleView(title: "", bold: true)) {
                        ForEach(routines) { routine in
                            CategoryRoutineView(settingVModel: settingVModel, routine: routine, modelController: modelContext, mainVModel: mainVModel)
                                .swipeActions {
                                    Button(role: .destructive) {
                                        withAnimation {
                                            triggerVibration(for: .impactOccurred)
                                            deleteRoutine(routine)
                                        }
                                    } label: {
                                        SettingSectionIconView(iconName: AppConstants.IconNames.trashCan)
                                    }
                                    Button {
                                        withAnimation {
                                            triggerVibration(for: .impactOccurred)
                                            editRoutine(routine)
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
                .listStyle(.grouped)
            } else {
                ContentUnavailableView(
                    AppConstants.AppMessage.noActivity,
                    systemImage: AppConstants.IconNames.taskComplatedTask,
                    description: Text("You don't have any routine activities yet.")
                )
            }
            
            RedoButtonView(viewState: $viewState, timer: $timer) {
                triggerVibration(for: .impactOccurred)
                redoLastAction()
            }
            
        }
        .reusableAlert($alert)
        .onDisappear{
            dismissRedoButton()
        }
        .sheet(isPresented: $addActivity, onDismiss: resetInputItem) {
            NavigationStack(path: $path) {
                ScrollView {
                    VStack {
                        CreateNewTaskFieldView(
                            addVModal: addVModal,
                            path: $path,
                            visibleTypes: [.routine],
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
        .navigationTitle("Routines")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AddButton(createNewActivity: $addActivity, color: settingVModel.selectedAccentColor)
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
    // MARK: - Handle Edit Activity
    /// Validates whether the routine is eligible for editing based on its current values,
    /// start and end dates, and the selected days of the week.
    /// Prevents invalid changes such as past-end routines or illogical date ranges.
    private func handleEditActivity() {
        // ✅ 1. Ensure a valid routine exists for editing
        guard let activity = addVModal.redoRoutine else {
            alert = AppAlert(
                title: "No Activity Found",
                message: "Something went wrong while loading the routine. Please try again.",
                cancelText: "Okay"
            )
            return
        }
        
        // ✅ 2. Convert selected days to weekday string for display/comparison (e.g., "1,3,5")
        let selectedDaysString = addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
        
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
        
        // ✅ 6. All validations passed — proceed with update
        editTodayActivity()
    }
    
    // MARK: - Add or Update Routine
    /// Creates and inserts a recurring routine task along with its linked `RoutineDataModel`.
    /// Validates required fields and ensures the end date is appropriate before saving.
    private func addRoutine() {
        // Compute the next valid weekday date from the selected days
        let firstValidStart = nextValidWeekday(from: addVModal.selectedDays, weekStart: historyVModel.weekStart)
        
        // Ensure end date is not before the next valid start
        guard isSameDate(firstDate: addVModal.endDate) || !isDateOlder(addVModal.endDate, than: firstValidStart) else {
            alert = AppAlert(
                title: "Invalid End Date",
                message: "Please choose an end date that comes on or after the current date.",
                cancelText: "Okay"
            )
            return
        }
        
        
        // Format selected days into a string
        let selectedDaysString = addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
        
        // Prepare common formatted data
        let cleanedTitle = cleanUpSpacing(from: addVModal.activityString, maxLength: addVModal.maxCharacterLimit)
        let cleanedNotes = cleanUpSpacing(from: addVModal.notes, maxLength: addVModal.maxCharacterLimit)
        let hexColor = addVModal.color.toHex() ?? "#FFFFFF"
        let generatedID = UUID()
        

        // Create RoutineDataModel
        let newRoutine = RoutineDataModel(
            id: generatedID,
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
        if isSameDate(firstDate: firstValidStart) {
            // Create associated ActivityTaskModel
            let newActivityTask = ActivityTaskModel(
                id: generatedID,
                name: cleanedTitle,
                colorHex: hexColor,
                startDate: firstValidStart,
                startTime: addVModal.selectedTime,
                complationTime: nil,
                daysOfWeek: selectedDaysString,
                taskType: .routine,
                notes: cleanedNotes,
                endDate: addVModal.endDate,
                category: addVModal.allSeletedCategories
            )
            
            newActivityTask.routine = newRoutine
            modelContext.insert(newActivityTask)
            print("Routine and Activity inserted")
        }
        
        // Insert both models into SwiftData and persist
        modelContext.insert(newRoutine)
        saveContext(modelContext: modelContext)
        // ✅ 5. Reset form and state after add or update
        resetInputItem()
    }
    
    
    private func deleteRoutine(_ routine: RoutineDataModel) {
        addVModal.redoRoutine = routine
        routine.isDeleted = true
        if let activity = currenActivity.first(where: { $0.id == routine.id }) {
            activity.isDeleted = true
            addVModal.redoActivity = activity
            print("activity found")
        } else {
            if let activity = currenActivity.first(where: { $0.activityText == routine.activityText }) {
                activity.isDeleted = true
                addVModal.redoActivity = activity
                print("activity found by text")
            }
        }
        showRedoButtonWithTimer()
        saveContext(modelContext: modelContext)
    }
    
    private func redoLastAction() {
        withAnimation(.spring()) {
            if let routine = addVModal.redoRoutine {
                routine.isDeleted = false
            }
            if let activity = addVModal.redoActivity {
                activity.isDeleted = false
            }
            saveContext(modelContext: modelContext)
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
        
        // Update routine data
        routine.endDate = addVModal.endDate
        routine.startDate = nextValidWeekday(from: addVModal.selectedDays, weekStart: historyVModel.weekStart)
        routine.selectedDays = addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
        routine.category = addVModal.allSeletedCategories
        routine.notes = cleanUpSpacing(from: addVModal.notes, maxLength: addVModal.maxCharacterLimit)
        routine.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
        routine.time = addVModal.selectedTime
        routine.activityText = cleanUpSpacing(from: addVModal.activityString, maxLength: addVModal.maxCharacterLimit)
        
        // Update mirrored activity data
        if let activity = addVModal.redoActivity {
            activity.activityText = routine.activityText
            activity.colorHex = routine.colorHex
            activity.startTime = routine.time ?? Date()
            activity.notes = routine.notes
            activity.startDate = routine.startDate
            activity.endDate = routine.endDate
            
            let newDaysOfWeek = addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
            if activity.daysOfWeek != newDaysOfWeek {
                activity.daysOfWeek = newDaysOfWeek
            }
            
            activity.category = routine.category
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
        addVModal.redoRoutine = nil
        showRoutineRequiredText = false
        addVModal.allSeletedCategories = []
        addActivity = false
    }
    
    private func editRoutine(_ routine: RoutineDataModel) {
        addVModal.isEditing = true
        addActivity = true
        addVModal.activityString = routine.activityText
        addVModal.color = Color(hex: routine.colorHex) ?? .gray
        addVModal.selectedTime = routine.time ?? Date()
        addVModal.notes = routine.notes ?? ""
        addVModal.selectedDays = Set(DayOfWeek.from(strings: routine.selectedDays))
        addVModal.endDate = routine.endDate ?? Date()
        addVModal.allSeletedCategories = routine.category ?? []
        addVModal.redoRoutine = routine
        if let activity = currenActivity.first(where: { $0.id == routine.id }) {
            addVModal.redoActivity = activity
        } else {
            if let activity = currenActivity.first(where: { $0.activityText == routine.activityText }) {
                addVModal.redoActivity = activity
            }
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


#Preview {
    //    RoutinedActivityView()
    //        .environment(RepeatedActivityViewModel())
}



