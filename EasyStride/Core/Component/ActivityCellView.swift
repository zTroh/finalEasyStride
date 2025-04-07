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
    @State private var isExpanded: Bool = false
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    let activity: ActivityTaskModel
    var modelContext: ModelContext
    /// Tracks the size of the checkbox view for animations.
    @State private var checkBoxSize: CGSize = .zero
    var showCheckbox: Bool 
    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading){
            VStack {
                HStack {
                    // Status Indicator for non-today tasks
                    if activity.taskType != .today {
                        StatusIndicatorView(color: indicatorColor)
                    }
                    // Activity Details
                    VStack(alignment: .leading) {
                        // Main title text
                        VStack(alignment: .leading, spacing: 0){
                            MainTextView(title: activity.activityText, color: getTextColor(for: resolvedColor))
                            
                            if let notes = activity.notes, !notes.isEmpty {
                                SmallImageView(iconName: AppConstants.IconNames.textAppend, color: getTextColor(for: resolvedColor))
                            }
                        }
                        .padding(.bottom, AppConstants.Spacing.small)
                        
                        VStack(alignment: .leading,spacing: AppConstants.Spacing.small) {
                            // Date and time for reminders
                            if activity.taskType == .reminder {
                                SubTextView(
                                    title: "Created: \(getMonthAndYear(from: activity.startTime))",
                                    color: getTextColor(for: resolvedColor)
                                )
                            }
                            
                            // Selected days for routines
                            if activity.taskType == .routine, let daysOfWeek = activity.daysOfWeek {
                                SubTextView(
                                    title: sortedAndFormattedSelectedDays(daysOfWeek),
                                    color: getTextColor(for: resolvedColor)
                                )
                            }
                            
                            // Completion time
                        
                                SubTextView(
                                    title: "Completed: \(getTime(from: activity.complationTime ?? Date()))",
                                    color: getTextColor(for: resolvedColor)
                                )
                               if let endDate = activity.endDate {
                                   SubTextView(
                                       title: "Ending: \(getMonthAndYear(from: endDate))",
                                       color: getTextColor(for: resolvedColor)
                                   )
                                }
                        }
                        
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    // Completion Checkbox for non-today tasks
                    if activity.taskType != .today && showCheckbox {
                        CheckBoxIconView(iconName: .complete)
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
                opacity: 9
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
            saveContext(modelContext: modelContext)
        }
    }
    private func updateOrCreateCurrentDay() {
        activity.isComplete = .pending
        activity.isCompleteString = false
        activity.complationTime = nil
        if mainVModel.dayStatus == nil {
            createNewCurrentDay()
        } else {
            mainVModel.dayStatus?.status = updateCurrentDayIfNeeded()
        }
    }
    /// Creates a new `EasyStride` instance for the current day with the given repeated activity.
    /// - Parameter repeated: The `RoutineDataModel` representing the repeated activity.
    private func createNewCurrentDay() {
        // Get the current date
        let currentDate = Date()
        
        // Create a new `EasyStride` instance
        let newDay = EasyStride(
            date: currentDate,
            dayOfMonth: Calendar.current.component(.day, from: currentDate),
            status: updateCurrentDayIfNeeded(),
            dateMarked: currentDate
        )
        // Insert the new `EasyStride` into the model context
        mainVModel.dayStatus = newDay
        modelContext.insert(newDay)
    }
    /// Updates the status of the current day based on the completion status of an activity.
    /// - Parameter status: The completion status of the activity, either `.complete`, `.pending`, or other.
    /// - Returns: The updated `Status` for the current day:
    ///   - `.checked`: All activities are complete.
    ///   - `.neutral`: Some activities are complete, but not all.
    ///   - `.none`: No activities are completed.
    private func updateCurrentDayIfNeeded() -> Status {
        mainVModel.decrementComplatedActivity()
        return mainVModel.isActivitiesCompleted() ? .checked : mainVModel.complatedActivity == 0 ? .none : .neutral
    }
    // MARK: - Helpers
    
    /// Determines the appropriate color for the status indicator based on the task type.
    private var indicatorColor: Color {
        switch activity.taskType {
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
