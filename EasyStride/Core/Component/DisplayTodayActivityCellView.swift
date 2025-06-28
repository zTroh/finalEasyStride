//
//  DisplayRoutineCellView.swift
//  EasyStride
//
//  Created by Zlanny on 1/17/25.
//
import SwiftUI
import SwiftData

/// A reusable view that displays a single activity for today (either a reminder or routine).
/// It includes visual indicators, color-coded detail text, and a completion checkbox.
struct DisplayTodayActivityCellView: View {
    // MARK: - Input
    let activity: ActivityTaskModel
    let activities: [ActivityTaskModel]
    let currentDay: EasyStride?
    let opacity: Bool // Determines whether to apply reduced background opacity
    var enableVibration: Bool
    
    // MARK: - Dependencies
    @Environment(HistoryViewModel.self) private var historyVModel: HistoryViewModel
    @Environment(MainViewModel.self) private var mainVModel
    @Environment(\.modelContext) private var modelContext
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true
    // MARK: - State
    @State private var checkBoxSize: CGSize = .zero
    @State private var alert: AppAlert?
    var body: some View {
        VStack(alignment: .leading) {
            HStack(spacing: AppConstants.Spacing.small) {
                // Leading indicator to show whether this is a reminder or routine
                StatusIndicatorView(color: taskTypeColor)
                // Activity title, note, and timing
                DisplayTodayActivityDetailView(
                    title: activity.activityText,
                    note: activity.notes,
                    status: activity.isComplete,
                    date: activity.startDate,
                    time: activity.isComplete == .complete ? activity.complationTime : activity.startTime,
                    color: opacity ? .white : textColor
                )
                
                // Completion checkbox
                CheckBoxIconView(iconName: activity.isComplete)
                    .onTapGesture {
                        if isSameDate(firstDate: activity.startDate), activity.taskType != .today {
                            toggleCompletion()
                        } else {
                            if !userDefaultsDateIsToday() {
                                synchronizeDataOnAppLaunch()
                            }
                        }
                        
                        
                        
                    }
            }
        }
        .activityBackgroundWithOverlay(
            resolvedColor: resolvedColor,
            strokeColor: resolvedColor,
            opacity: opacity ? AppConstants.OpacityTests.background : 9
        )
        .cornerRadius(AppConstants.Sizes.cornerRadius)
    }
    // MARK: Synchronize Data on App Launch
    private func synchronizeDataOnAppLaunch() {
        Task(priority: .background) { @MainActor in
            await synchronizeData()
        }
    }


    // MARK: Main Synchronization Function
    @MainActor
    private func synchronizeData() async {
        let modelContext = modelContext
        
        // Fetch routines, reminders, and activity tasks sequentially
        let routines = await fetchRoutinesForToday(using: modelContext)
        let activityTasks = await fetchActivityTasksForToday(using: modelContext)
        _ = await fetchEasyStrideModelForToday(using: modelContext)
        
        // Ensure modelContext is used safely inside the main actor context
        await withTaskGroup(of: Void.self) { group in
            group.addTask { @MainActor in
                synchronizeActivityTasks(routines: routines, activityTasks: activityTasks, modelContext: modelContext, weekStart: historyVModel.weekStart)
            }
        }
    }
    // MARK: - Computed Properties
    
    /// Determines the base color of the task.
    private var resolvedColor: Color {
        Color(hex: activity.colorHex) ?? .gray
    }
    
    /// Returns text color depending on completion and user setting.
    private var textColor: Color {
        getTextColor(for: resolvedColor)
    }
    
    /// Returns the color for the status indicator based on task type.
    private var taskTypeColor: Color {
        activity.taskType == .reminder
        ? AppConstants.Colors.reminder
        : activity.taskType == .routine ? AppConstants.Colors.routine : Color.gray
    }
    
    // MARK: - Logic
    
    /// Toggles the completion state of the activity.
    private func toggleCompletion() {
        if enableVibration {
            triggerVibration(for: .impactOccurred)
        }
        
        activity.isComplete = (activity.isComplete == .complete) ? .pending : .complete
        activity.isCompleteString = activity.isComplete == .complete
        activity.complationTime = (activity.isComplete == .complete) ? Date() : nil
        if activity.isComplete == .complete {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [activity.id.uuidString])
            UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [activity.id.uuidString])
        } else {
           if notificationsEnabled {
               scheduleNotification(for: activity, titlle: activity.taskType ?? .routine)
            }
        }
        updateOrCreateCurrentDay()
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }
    private func updateOrCreateCurrentDay() {
        guard let _ = currentDay else {
            createNewCurrentDay(with: activity.isComplete)
            return
        }
        mainVModel.dayStatus?.status = evaluateCompletionStatus(for: activities)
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
            status: evaluateCompletionStatus(for: activities),
            dateMarked: currentDate
        )
        // Insert the new `EasyStride` into the model context
        mainVModel.dayStatus = newDay
        modelContext.insert(newDay)
    }
    
}
#Preview {
    // Create a mock EasyStride for the current day
    let mockDay = EasyStride(
        date: Date(),
        dayOfMonth: Calendar.current.component(.day, from: Date()),
        status: .neutral,
        dateMarked: Date()
    )
    
    // Create a sample ActivityTaskModel with mock data
    let mockActivity = ActivityTaskModel(
        id: UUID(),
        name: "Mock Task",
        colorHex: "#34C759",
        startDate: Date(),
        startTime: Date(),
        complationTime: nil,
        daysOfWeek: "2,3,4",
        taskType: .routine,
        notes: "This is a test note for preview",
        isComplete: .pending,
        isCompleteString: false,
        regular: false,
        endDate: nil,
        category: []
    )
    
    DisplayTodayActivityCellView(
        activity: mockActivity, activities: [],
        currentDay: mockDay,
        opacity: false, enableVibration: true
    )
    .modelContainer(for: [ActivityTaskModel.self, EasyStride.self], inMemory: true)
    .environment(MainViewModel()) // Inject MainViewModel for preview
}
