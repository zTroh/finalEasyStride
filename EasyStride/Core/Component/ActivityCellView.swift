//
//  ActivityCellView.swift
//  EasyStride
//
//  Created by Zlanny on 1/3/25.
//

import SwiftUI
import SwiftData

/// A reusable view representing a single activity (reminder or routine) with its details.
struct ActivityCellView: View {
    // MARK: - Properties
    @State private var isExpanded: Bool = false // Tracks whether the section is expanded
    /// Query for fetching reminders filtered by the current predicate.
    let reminders: [ReminderDataModel]?
    
    /// Query for fetching routines filtered by the current day's predicate.
    let routines: [RoutineDataModel]?
    /// Access to the main view model for global state and actions.
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    
    /// The activity data model being displayed.
    let activity: ActivityTaskModel
    let currentActivities: [ActivityTaskModel]
    /// The SwiftData model context for saving or modifying data.
    var modelContext: ModelContext
    
    /// Specifies the type of task (e.g., `today`, `reminder`, or `routine`).
    var taskType: TaskType
    
    /// Tracks the size of the checkbox view for animations.
    @State private var checkBoxSize: CGSize = .zero
    
    /// Represents the current day's activities, if available.
    let currentDay: EasyStride?
    
    /// Sets the opacity for the activity's background overlay.
    var opacity: Double = AppConstants.OpacityTests.background
    
    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading){
            VStack {
                HStack {
                    // Status Indicator for non-today tasks
                    if taskType != .today {
                        StatusIndicatorView(color: indicatorColor)
                    }
                    // Activity Details
                    VStack(alignment: .leading) {
                        // Main title text
                        VStack(alignment: .leading, spacing: 0){
                            MainTextView(title: activity.text, color: getTextColor(for: resolvedColor))
                            if let notes = activity.notes, !notes.isEmpty {
                                SmallImageView(iconName: AppConstants.IconNames.textAppend, color: getTextColor(for: resolvedColor))
                            }
                        }
                        .padding(.bottom, AppConstants.Spacing.small)
                        
                        // Date and time for reminders
                        if taskType == .reminder {
                            SubTextView(
                                title: "Start: \(getMonthAndYear(from: activity.startTime))",
                                color: getTextColor(for: resolvedColor)
                            )
                        }
                        
                        // Selected days for routines
                        if taskType == .routine, let daysOfWeek = activity.daysOfWeek {
                            SubTextView(
                                title: formatSelectedDays(daysOfWeek.split(separator: ",").map { String($0) }),
                                color: getTextColor(for: resolvedColor)
                            )
                        }
                        
                        // Completion time
                        SubTextView(
                            title: "Completed: \(getMonthAndYear(from: activity.complationTime ?? Date())) - \(getTime(from: activity.complationTime ?? Date()))",
                            color: getTextColor(for: resolvedColor)
                        )
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    // Completion Checkbox for non-today tasks
                    if taskType != .today {
                        CheckBoxIconView(iconName: .complete)
                            .checkBoxWithLottie(status: .complete, checkBoxSize: $checkBoxSize)
                            .onTapGesture {
                                toggleCompletion()
                            }
                    }
                }
                if let category = activity.category, category.count > 0  {
                    CateroyListView(categoryList: category)
                }
            }
            .activityBackgroundWithOverlay(
                resolvedColor: resolvedColor,
                strokeColor: resolvedColor,
                opacity: opacity
            )
            // Expanded Content
            if let notes = activity.notes, !notes.isEmpty, isExpanded {
                SubTextView(title: notes, color: .black)
                    .padding()
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .background(Color(AppConstants.Colors.notePadColor))
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        .onTapGesture {
            withAnimation {
                isExpanded.toggle()
            }
        }
        
    }
    private func toggleCompletion() {
        withAnimation {
            triggerVibration(for: .impactOccurred)
            updateOrCreateCurrentDay()
            saveContext()
        }
    }
    private func updateOrCreateCurrentDay() {
        if activity.taskType == .reminder {
            if let newReminder = reminders?.first(where: {$0.id == activity.id}){
                newReminder.status = .pending
            }
        }
        if activity.taskType == .routine {
            if let newRoutine = routines?.first(where: {$0.id == activity.id}){
                newRoutine.status = .pending
            }
        }
        if let currentActivities = currentActivities.first(where: { $0.id == activity.id }) {
            modelContext.delete(currentActivities)
        }
        currentDay?.status = updateCurrentDayIfNeeded()
    }
    private func updateCurrentDayIfNeeded() -> Status {
        mainVModel.decrementLiveComplatedActivitySize()
        return mainVModel.liveComplatedActivitySize == 0 ? .none : .neutral
    }
    // Save the context after any changes
    private func saveContext() {
        do {
            try modelContext.save()
            print("Context saved successfully!")
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
        }
    }
    // MARK: - Helpers
    
    /// Determines the appropriate color for the status indicator based on the task type.
    private var indicatorColor: Color {
        switch taskType {
        case .reminder:
            return AppConstants.Colors.reminder
        case .routine:
            return AppConstants.Colors.routine
        default:
            return .clear
        }
    }
    
    /// Resolves the activity's color based on its `colorHex` value.
    private var resolvedColor: Color {
        Color(hex: activity.colorHex) ?? .gray
    }
}
