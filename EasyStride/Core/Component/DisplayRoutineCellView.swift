//
//  DisplayRoutineCellView.swift
//  EasyStride
//
//  Created by Zlanny on 1/17/25.
//

import SwiftUI
import SwiftData

struct DisplayRoutineCellView: View {
    let activity: ActivityTaskModel
    let currentDay: EasyStride?
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(\.modelContext) private  var modelContext: ModelContext
    @State private var checkBoxSize: CGSize = .zero
    let opacity: Bool
    var body: some View {
        VStack {
        HStack {
            StatusIndicatorView(color: .green)
            HomeScreenActivityReminderView(title: activity.activityText, note: activity.notes, status: activity.isComplete, date: activity.startTime, time: activity.isComplete == .complete ? activity.complationTime : activity.startTime,color: opacity ? .white : getTextColor(for: resolvedColor))
            CheckBoxIconView(iconName: activity.isComplete)
                .onTapGesture {
                    toggleCompletion()
                }
        }
//            if let category = activity.category, category.count > 0  {
//                CateroyListView(categoryList: category)
//            }
    }
        .activityBackgroundWithOverlay(resolvedColor: resolvedColor, strokeColor: resolvedColor, opacity: opacity ? AppConstants.OpacityTests.background : 9)
        .cornerRadius(AppConstants.Sizes.cornerRadius)
    }
    private var resolvedColor: Color {
        Color(hex: activity.colorHex) ?? .gray
    }
    
    private func toggleCompletion() {
        withAnimation {
            triggerVibration(for: .impactOccurred)
            activity.isComplete = (activity.isComplete == .complete) ? .pending : .complete
            activity.isCompleteString = activity.isComplete == .complete ? true : false
            if activity.isComplete == .complete {
                activity.complationTime = Date()
            }else {
                activity.complationTime = nil
            }
            updateOrCreateCurrentDay()
            saveContext(modelContext: modelContext)
        }
    }
    
    /// Updates the `currentDay` with the specified repeated activity.
    /// - Parameter repeated: The `RoutineDataModel` representing the repeated activity.
    private func updateOrCreateCurrentDay() {
        // Ensure the current day exists
        guard let _ = currentDay else {
            createNewCurrentDay(with: activity.isComplete)
            return
        }
        if activity.isComplete == .pending {
            mainVModel.dayStatus?.status = updateCurrentDayIfNeeded(with: .pending)
        } else {
            mainVModel.dayStatus?.status = updateCurrentDayIfNeeded(with: .complete)
        }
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
            status: updateCurrentDayIfNeeded(with: status),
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
    private func updateCurrentDayIfNeeded(with status: CompletionStatus) -> Status {
        
        switch status {
        case .complete:
            // Decrement the count of completed activities
            
            mainVModel.incrementComplatedActivity()
            // If all activities are complete and there are still live activities
            if mainVModel.isActivitiesCompleted() && mainVModel.complatedActivity > 0 && mainVModel.numberOfActivity > 0 {
                return .checked
            }
            // If there are still some completed activities but not all
            else if mainVModel.complatedActivity > 0 {
                return .neutral
            }
            // No completed or live activities remaining
            return .none
             
        case .pending:
            mainVModel.decrementComplatedActivity()
            // Check if all activities are complete or there are no live activities
            if mainVModel.isActivitiesCompleted() && mainVModel.complatedActivity > 0 && mainVModel.numberOfActivity > 0 {
                return .checked
            }
            // If there are no live or completed activities
            else if mainVModel.numberOfActivity == 0 && mainVModel.complatedActivity == 0 {
                return .none
            }
            // If some activities are completed
            else if mainVModel.complatedActivity > 0 {
                return .neutral
            }
            // Default fallback
            return .none
            
        default:
            // Default to `.none` if the status doesn't match known cases
            return .none
        }
    }
}

