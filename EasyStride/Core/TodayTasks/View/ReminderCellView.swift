//
//  ReminderCellView.swift
//  EasyStride
//
//  Created by Zlanny on 1/2/25.
//

import SwiftUI
import SwiftData

struct ReminderCellView: View {
    let reminder: ReminderDataModel
    let currentDay: EasyStride?
    var opacity: Double = AppConstants.OpacityTests.background
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    var modelContext: ModelContext
    @State private var checkBoxSize: CGSize = .zero // Tracks the size of the CheckBoxIconView

    var body: some View {
        HStack(spacing: AppConstants.Spacing.small) {
            StatusIndicatorView(color: .purple)
            ReminderDetailsView(title: reminder.activities.name, status: reminder.status, date: reminder.date, time: reminder.time)
            CheckBoxIconView(iconName: reminder.status)
                .checkBoxWithLottie(status: reminder.status, checkBoxSize: $checkBoxSize)
                .onTapGesture {
                    toggleCompletion(for: reminder)
                }
        }
        .activityBackgroundWithOverlay(resolvedColor: resolvedColor, strokeColor: resolvedColor, opacity: opacity)
    }

    private var resolvedColor: Color {
        Color(hex: reminder.colorHex) ?? .gray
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
        if let currentDay = currentDay {
            currentDay.status = updateCurrentDayIfNeeded(with: reminder.status)
        } else {
            createNewCurrentDay(with: reminder)
        }
    }

    private func createNewCurrentDay(with reminder: ReminderDataModel) {
        let currentDate = Date()
        let newDay = EasyStride(
            date: currentDate,
            dayOfMonth: Calendar.current.component(.day, from: currentDate),
            status: updateCurrentDayIfNeeded(with: reminder.status),
            dateMarked: currentDate
        )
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
