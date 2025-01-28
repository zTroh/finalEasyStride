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
    var body: some View {
        VStack {
        HStack {
            StatusIndicatorView(color: .green)
            RoutineDetailsView(title: activity.text, note: activity.notes, status: activity.isComplete, selectedDays: activity.routine?.selectedDays ?? "", time: activity.routine?.time, lineLimit: true, color: .white)
            CheckBoxIconView(iconName: activity.isComplete)
                .checkBoxWithLottie(status: activity.isComplete, checkBoxSize: $checkBoxSize)
                .onTapGesture {
                    toggleCompletion()
                }
        }
            if let category = activity.category, category.count > 0  {
                CateroyListView(categoryList: category)
            }
    }
        .activityBackgroundWithOverlay(resolvedColor: resolvedColor, strokeColor: resolvedColor, opacity: AppConstants.OpacityTests.background)
        .cornerRadius(AppConstants.Sizes.cornerRadius)
    }
    private var resolvedColor: Color {
        Color(hex: activity.colorHex) ?? .gray
    }
    
    private func toggleCompletion() {
        withAnimation {
            triggerVibration(for: .impactOccurred)
            activity.isComplete = (activity.isComplete == .complete) ? .pending : .complete
            activity.isCompleteString = activity.isComplete.rawValue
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
    
    private func updateCurrentDayIfNeeded(with status: CompletionStatus) -> Status {
        switch status {
        case .complete:
            mainVModel.incrementLiveComplatedActivitySize()
            return mainVModel.isActivitiesCompleted() ? .checked : .neutral
        case .pending:
            mainVModel.decrementLiveComplatedActivitySize()
            return mainVModel.liveComplatedActivitySize == 0 ? .none : .neutral
        default:
            return .none
        }
    }
}

