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
    let currentDay: EasyStride?
    let opacity: Bool // Determines whether to apply reduced background opacity
    var enableVibration: Bool
    
    // MARK: - Dependencies
    @Environment(MainViewModel.self) private var mainVModel
    @Environment(\.modelContext) private var modelContext
    
    // MARK: - State
    @State private var checkBoxSize: CGSize = .zero
    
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
                        if isSameDate(firstDate: activity.startDate) {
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
        let easyStride = await fetchEasyStrideModelForToday(using: modelContext)
        
        // Ensure modelContext is used safely inside the main actor context
        await withTaskGroup(of: Void.self) { group in
            group.addTask { @MainActor in
                synchronizeActivityTasks(routines: routines, activityTasks: activityTasks, modelContext: modelContext)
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
        : AppConstants.Colors.routine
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
        
        updateOrCreateCurrentDay()
        saveContext(modelContext: modelContext)
    }
    
    /// Updates the current day’s status, or creates a new `EasyStride` entry if one doesn’t exist.
    private func updateOrCreateCurrentDay() {
        guard let _ = currentDay else {
            createNewCurrentDay(with: activity.isComplete)
            return
        }
    }
    
    /// Creates and inserts a new `EasyStride` object for the current day.
    private func createNewCurrentDay(with status: CompletionStatus) {
        let currentDate = Date()
        
        let newDay = EasyStride(
            date: currentDate,
            dayOfMonth: Calendar.current.component(.day, from: currentDate),
            status: Status.none,
            dateMarked: currentDate
        )
        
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
        activity: mockActivity,
        currentDay: mockDay,
        opacity: false, enableVibration: true
    )
    .modelContainer(for: [ActivityTaskModel.self, EasyStride.self], inMemory: true)
    .environment(MainViewModel()) // Inject MainViewModel for preview
}
