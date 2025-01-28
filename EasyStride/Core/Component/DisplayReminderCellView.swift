//
//  DisplayReminderCellView.swift
//  EasyStride
//
//  Created by Zlanny on 1/17/25.
//

import SwiftUI
import SwiftData

struct DisplayReminderCellView: View {
    /// The activity data model being displayed.
    let activity: ActivityTaskModel
    let currentDay: EasyStride?
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(\.modelContext) private  var modelContext: ModelContext
    @State private var checkBoxSize: CGSize = .zero // Tracks the size of the CheckBoxIconView
    var body: some View {
        VStack {
        HStack(spacing: AppConstants.Spacing.small) {
            StatusIndicatorView(color: AppConstants.Colors.reminder)
            ReminderDetailsView(title: activity.text, note: activity.notes, status: activity.isComplete, date: activity.startTime, time: activity.reminder?.time,color: .white, lineLimit: true)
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

    private func updateOrCreateCurrentDay() {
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
