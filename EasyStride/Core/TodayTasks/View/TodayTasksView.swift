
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
    @Environment(\.modelContext) private var modelContext: ModelContext

    @Environment(\.presentationMode) var presentationMode
    @State private var addActivity = false
    @State private var showAlert = false
    @State private var showRequiredText = false
    @State private var showRCategorySheet = false
    
    // MARK: - Body
    var body: some View {
        NavigationStack {
            ZStack {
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
            }
            .sheet(isPresented: $addActivity, onDismiss: {
                if addVModal.isEditing {
                    resetInputItem()
                }
            }, content: {
                createNewActivityView()
                    .presentationDetents([.medium, .large])
            })
            .sheet(isPresented: $showRCategorySheet, onDismiss: {
                addActivity.toggle()
            }, content: {
                SFCategorySelectionView(name: $addVModal.categoryName, image: $addVModal.categoryImage, categoryColor: $addVModal.categoryColor)
                    .presentationDetents([.medium, .large])
            })
            .alert(isPresented: $showAlert) {
                Alert(
                    title: Text("Invalid Date"),
                    message: Text("The selected date is older than the current date!"),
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
    
    // MARK: - Sections
    private var completedActivitiesSection: some View {
        Group {
            if let currentDay = currentDay.first, hasCompletedActivities {
                Section(header: HeaderTitleView(title: "Completed", bold: true)) {
                    ForEach(currentDay.activities) { activity in
                        ActivityCellView(reminders: reminders, routines: routines, activity: activity, modelContext: modelContext, taskType: activity.taskType ?? .today, currentDay: currentDay, opacity: 9)
                            .swipeActions {
                                Button(role: .destructive) { deleteActivity(activity) } label: { Text("Delete")
                                }
                                Button { editActivity(activity) } label: { Text("Edit")
                                }
                            }
                    }
                    
                }
            } else {
                ContentUnavailableView(
                    "Completed Activities",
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
                ContentUnavailableView(
                    "All Activities Completed",
                    systemImage: AppConstants.IconNames.taskAllComplatedTask,
                    description: Text("Great job! You have completed all your \(addVModal.taskType == .today ? "" : addVModal.taskType == .reminder ? "reminders" : "routines") activities.")
                )
            } else {
                // Show a message when no incomplete activities exist.
                ContentUnavailableView(
                    "No Incomplete Activities",
                    systemImage: AppConstants.IconNames.taskIncomplatedTask,
                    description: Text("You don't have any incomplete activities.")
                )
            }
            
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
    
    private func activityCell(for activity: CombinedActivity) -> some View {
        switch activity {
        case .reminder(let reminder):
            return AnyView(ReminderCellView(reminder: reminder, currentDay: currentDay.first, modelContext: modelContext)
                .swipeActions {
                    Button(role: .destructive) { deleteReminder(reminder) } label: { Text("Delete") }
                    Button { editReminder(editReminderID: reminder.id) } label: { Text("Edit") }
                })
        case .routine(let routine):
            return AnyView(RoutineCellView(routine: routine, currentDay: currentDay.first, modelContext: modelContext)
                .swipeActions {
                    Button(role: .destructive) { deleteRoutine(routine) } label: { Text("Delete activityCell") }
                    Button { editRoutine(editRoutineID: routine.id) } label: { Text("Edit") }
                })
        }
    }
    
    // MARK: - Computed Properties
    private var hasCompletedActivities: Bool {
        currentDay.first?.activities.count ?? 0 > 0
    }
    
    private var hasPendingActivities: Bool {
        !filteredIncompleteActivities.isEmpty
    }
    
    private var filteredIncompleteActivities: [CombinedActivity] {
        return getPendingAndXmardownCombined(reminders: reminders, routines: routines)
    }
    
    // MARK: - Helper Functions
    private func createNewActivityView() -> some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: AppConstants.Spacing.small) {
                    VStack(alignment: .leading) {
                        SelectActivityView(vModel: addVModal, color: addVModal.color, title: $addVModal.activityString)
                            .padding(.top, AppConstants.Spacing.medium)
                            .padding(.leading, showRequiredText ? AppConstants.Spacing.small : 0)
                            .background(RoundedRectangle(cornerRadius: 10).stroke(showRequiredText ? Color.red : Color.clear, lineWidth: 2))
                        if showRequiredText {
                            MidStringView(title: "Field is required", color: .red)
                        }
                    }
                    
                    if addVModal.taskType == .routine {
                        SelectDaysOfTheWeekView(selectedDays: $addVModal.selectedDays, color: addVModal.color)
                        Divider()
                    }
                    
                    SelectTimeView(startDate: $addVModal.selectedTime, color: addVModal.color)
                    
                    if addVModal.taskType == .reminder {
                        Divider()
                        SelectDateView(selectedDate: $addVModal.selectedDate, color: addVModal.color)
                        Divider()
                        RepeatSelectionView(selectedRepeatOption: $addVModal.selectedRepeatOption, repeatOptions: addVModal.repeatOptions,color: addVModal.color)
                    }
                    
                    Divider()
                    
                    HStack(spacing: AppConstants.Spacing.small) {
                        HStack {
                            SettingSectionIconView(iconName: AppConstants.IconNames.taskComplatedTask, color: addVModal.color)
                            MidStringView(title: "Task Type", color: addVModal.color)
                        }
                        TaskTypePickerView(selectedTaskType: $addVModal.taskType)
                    }
                    Divider()
                    HStack {
                        
                        NavigationLink(destination: SelectCategoryView(selectedSymbols: $addVModal.selectedSymbols)) {
                        HStack {
                            SettingSectionIconView(iconName: "tray.full", color: addVModal.color)
                            MidStringView(title: "Category", color: addVModal.color)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(addVModal.selectedSymbols.sorted(), id: \.self) { symbol in
                                        SelectedCategoryView(symbol: symbol, categoryName: symbol) {
                                            addVModal.selectedSymbols.remove(symbol)
                                        }
                                        .id(symbol) // Assign unique IDs for scrolling
                                    }
                                }
                                .padding()
                            }
                            .background(Color.black.opacity(0.1))
                            .cornerRadius(10)
                            .padding(.horizontal)
                           
                        }
                    }
                        NavigationLink {
                            SFCategorySelectionView(name: $addVModal.categoryName, image: $addVModal.categoryImage, categoryColor: $addVModal.categoryColor)
                        } label: {
                            SettingSectionIconView(iconName: "plus", color: addVModal.color)
                        }

                }
                    Divider()
                    HStack {
                        ColorPicker(selection: $addVModal.color) {
                            HStack {
                                SettingSectionIconView(iconName: "paintbrush", color: addVModal.color)
                                MidStringView(title: "Color", color: addVModal.color)
                            }
                        }
                        SelectColorView(color: $addVModal.color)
                    }
                    Divider()
                    AddTaskNoteView(color: addVModal.color, notes: $addVModal.notes)
                    Divider()
                    
                    
                    Button {
                        handleAddOrUpdateActivity()
                    } label: {
                        HStack {
                            SettingSectionIconView(iconName: "square.and.arrow.down",color: getTextColor(for:  addVModal.color))
                            MidStringView(title: addVModal.isEditing ? "Update" : "Add", color: getTextColor(for:  addVModal.color))
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .customButtonStyle(color: nil, backGroundColor: addVModal.color)
                    .safeAreaPadding(.bottom)
                }
            }
            .padding()
        }
    }
    
    private func handleAddOrUpdateActivity() {
        guard !addVModal.activityString.isEmpty else {
            showRequiredText = true
            return
        }
        if addVModal.isEditing {
            if let editActivityID = addVModal.editActivityID {
                editTodayActivity(editActivityID: editActivityID)
            } else if let _ = addVModal.editRoutineID {
                editSubRoutine()
            } else if let _ = addVModal.editReminderID {
                editSubReminder()
            }
        } else {
            switch addVModal.taskType {
            case .reminder: addReminder()
            case .routine: addRoutine()
            case .today: addOrUpdateTodayActivity()
            }
        }
        resetInputItem()
    }
    
    private func resetModalState() {
        addVModal.isEditing = false
        addVModal.editActivityID = nil
        addVModal.editRoutineID = nil
        addVModal.editReminderID = nil
        showAlert = false
        addVModal.activityString = ""
        addActivity = false
    }
    private func resetInputItem() {
        addVModal.activityString = ""
        addVModal.color = .white
        addVModal.selectedTime = Date()
        addVModal.selectedDate = Date()
        addVModal.selectedDays  = []
        addVModal.notes = ""
        showRequiredText = false
        resetModalState()
    }
    
    // MARK: - Add or Update Reminder
    func addReminder() {
        guard !addVModal.activityString.isEmpty else { return }
        mainVModel.incrementLiveActivitySize()
        let newReminder = ReminderDataModel(
            id: UUID(),
            date: addVModal.selectedDate,
            time: addVModal.selectedTime,
            text: addVModal.activityString,
            status: .pending,
            colorHex: addVModal.color.toHex() ?? "#FFFFFF",
            isEmoji: false, category: nil
        )
        modelContext.insert(newReminder)
        
        saveContext()
    }
    
    // MARK: - Add or Update Routine
    func addRoutine() {
        guard !addVModal.activityString.isEmpty else { return }
        mainVModel.incrementLiveActivitySize()
        let newRoutine = RoutineDataModel(
            id: UUID(),
            date: Date(),
            time: addVModal.selectedTime,
            status: .pending,
            title: addVModal.activityString,
            selectedDays: addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ","),
            colorHex: addVModal.color.toHex() ?? "#FFFFFF",
            isEmoji: false,
            isDeleted: false
        )
        modelContext.insert(newRoutine)
        saveContext()
    }
    
    // MARK: - Add or Update Today Activity
    func addOrUpdateTodayActivity() {
        guard !addVModal.activityString.isEmpty else { return }
        
        if let currentDay = currentDay.first {
            let newActivity = ActivityEmoji(
                id: UUID(),
                name: addVModal.activityString,
                isSelected: false,
                colorHex: addVModal.color.toHex() ?? "#FFFFFF",
                startTime: addVModal.selectedDate,
                complationTime: Date(),
                taskType: .today
            )
            currentDay.activities.append(newActivity)
            
        } else {
            createNewDay(for: ActivityEmoji(
                id: UUID(),
                name: addVModal.activityString,
                isSelected: false,
                colorHex: addVModal.color.toHex() ?? "#FFFFFF",
                startTime: addVModal.selectedDate,
                complationTime: Date(),
                taskType: .today
            ))
        }
        saveContext()
    }
    
    // MARK: - Delete Activity
    func deleteActivity(_ activity: ActivityEmoji) {
        guard let currentDay = currentDay.first else { return }
        currentDay.activities.removeAll { $0.id == activity.id }
        if activity.taskType == .reminder {
            if let reminder = reminders.first(where: { $0.id == activity.id }) {
                deleteReminder(reminder)
            }
        } else if activity.taskType == .routine {
            if let routine = routines.first(where: { $0.id == activity.id }) {
                deleteRoutine(routine)
            }
        }
        saveContext()
    }
    
    // MARK: - Delete Reminder
    func deleteReminder(_ reminder: ReminderDataModel) {
        reminder.isDeleted = true
        updateCurrentDayAfterDeletion(with: reminder.status)
        saveContext()
    }
    
    // MARK: - Delete Routine
    func deleteRoutine(_ routine: RoutineDataModel) {
        routine.isDeleted = true
        updateCurrentDayAfterDeletion(with: routine.status)
        saveContext()
    }
    // MARK: - Edit Today Activity
    func editTodayActivity(editActivityID: UUID) {
        guard let currentDay = currentDay.first else { return }
        if let index = currentDay.activities.firstIndex(where: { $0.id == editActivityID }) {
            var activity = currentDay.activities[index]
            activity.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
            activity.complationTime = Date()
            activity.startTime = addVModal.selectedTime
            activity.text = addVModal.activityString
            if activity.taskType == .routine {
                activity.daysOfWeek = addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
                let routine = routines.first { $0.id == activity.id }
                if let routine {
                    routine.text = activity.text
                    routine.colorHex = activity.colorHex
                    routine.selectedDays =  addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
                    routine.time = activity.startTime
                }
            }
            
            if activity.taskType == .reminder {
                let reminder = reminders.first { $0.id == activity.id }
                if let reminder {
                    reminder.text = activity.text
                    reminder.colorHex = activity.colorHex
                    reminder.time = activity.startTime
                }
            }
            currentDay.activities[index] = activity
        }
        saveContext()
    }
    
    
    // MARK: - Edit Activity
    func editActivity(_ activity: ActivityEmoji) {
        addVModal.isEditing = true
        addActivity.toggle()
        addVModal.activityString = activity.text
        addVModal.color = Color(hex: activity.colorHex) ?? .gray
        addVModal.selectedTime = activity.startTime ?? Date()
        addVModal.editActivityID = activity.id
        addVModal.taskType = activity.taskType ?? .today
        if activity.taskType == .routine, let daysOfWeek = activity.daysOfWeek {
            addVModal.selectedDays = Set(DayOfWeek.from(strings: daysOfWeek))
        }
    }
    
    // MARK: - Edit Reminder
    func editReminder(editReminderID: UUID) {
        if let reminder = reminders.first(where: { $0.id == editReminderID }) {
            addVModal.isEditing = true
            addActivity.toggle()
            addVModal.activityString = reminder.text
            addVModal.color = Color(hex: reminder.colorHex) ?? .gray
            addVModal.selectedDate = reminder.date
            addVModal.selectedTime = reminder.time ?? Date()
            addVModal.editReminderID = reminder.id
            
        }
    }
    // MARK: - Edit Reminder
    func editSubReminder() {
        if let reminder = reminders.first(where: { $0.id == addVModal.editReminderID }) {
            reminder.text = addVModal.activityString
            reminder.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
            reminder.date = addVModal.selectedDate
            reminder.time = addVModal.selectedTime
            saveContext()
        }
        
    }
    
    // MARK: - Edit Routine
    func editRoutine(editRoutineID: UUID) {
        if let routine = routines.first(where: { $0.id == editRoutineID }) {
            addVModal.isEditing = true
            addActivity.toggle()
            addVModal.activityString = routine.text
            addVModal.color = Color(hex: routine.colorHex) ?? .gray
            addVModal.selectedTime = routine.time ?? Date()
            addVModal.selectedDays = Set(DayOfWeek.from(strings: routine.selectedDays))
            addVModal.editRoutineID = routine.id
        }
        
    }
    // MARK: - Edit Routine
    func editSubRoutine() {
        if let routine = routines.first(where: { $0.id == addVModal.editRoutineID }) {
            
            
            
            routine.date = addVModal.selectedDate
            routine.time = addVModal.selectedTime
            routine.selectedDays = addVModal.selectedDays.map { "\($0.rawValue)" }.joined(separator: ",")
            routine.text = addVModal.activityString
            routine.colorHex = addVModal.color.toHex() ?? "#FFFFFF"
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
    
    
    /// Creates a new day and adds the provided activity.
    /// - Parameter activity: The activity to add to the new day.
    private func createNewDay(for activity: ActivityEmoji) {
        let currentDate = Date()
        let newDay = EasyStride(
            date: currentDate,
            dayOfMonth: Calendar.current.component(.day, from: currentDate),
            status: Status.none,
            dateMarked: currentDate
        )
        newDay.activities.append(activity)
        modelContext.insert(newDay)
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
                SubHeaderIconView(iconName: "plus")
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
