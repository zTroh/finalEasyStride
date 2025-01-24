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
//                    toggleCompletion(for: reminder)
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

    private func toggleCompletion(for reminder: ReminderDataModel) {
        withAnimation {
            triggerVibration(for: .impactOccurred)
            reminder.status = (reminder.status == .complete) ? .pending : .complete
            updateOrCreateCurrentDay(for: reminder)
            saveContext()
        }
    }

    private func updateOrCreateCurrentDay(for reminder: ReminderDataModel) {
        // Ensure the current day exists
        // Ensure the current day exists
//        if reminder.status == .pending {
//            if let currentActivities = currentActivities.first(where: { $0.id == reminder.id }) {
//                modelContext.delete(currentActivities)
//            }
//            if let currentDay = currentDay {
//                currentDay.status = updateCurrentDayIfNeeded(with: .pending)
//            }
//        } else {
//            let newActivity = ActivityTaskModel(id: reminder.id, name: reminder.text, colorHex: reminder.colorHex, startTime: reminder.time ?? Date(), complationTime: Date(), taskType: .reminder,notes: reminder.notes,category: reminder.category)
//            modelContext.insert(newActivity)
//            if let currentDay = currentDay {
//                currentDay.status = updateCurrentDayIfNeeded(with: .complete)
//            } else {
//                createNewCurrentDay(with: reminder.status)
//            }
//        }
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
        modelContext.insert(newDay)
    }

    private func saveContext() {
        do {
            try modelContext.save()
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
        }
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
