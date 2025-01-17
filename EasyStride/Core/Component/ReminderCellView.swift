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
    var color = Color.white
    var lineLimit: Bool = false
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    var modelContext: ModelContext
    @State private var checkBoxSize: CGSize = .zero // Tracks the size of the CheckBoxIconView
    @State private var isExpanded: Bool = false // Tracks whether the section is expanded
    var body: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
            HStack(spacing: AppConstants.Spacing.small) {
                StatusIndicatorView(color: AppConstants.Colors.reminder)
                ReminderDetailsView(title: reminder.text, note: reminder.notes, status: reminder.status, date: reminder.startDate, time: reminder.time,color: color, lineLimit: lineLimit)
                CheckBoxIconView(iconName: reminder.status)
                    .checkBoxWithLottie(status: reminder.status, checkBoxSize: $checkBoxSize)
                    .onTapGesture {
                        toggleCompletion(for: reminder)
                    }
            }
            .activityBackgroundWithOverlay(resolvedColor: resolvedColor, strokeColor: resolvedColor, opacity: opacity)
            if let notes = reminder.notes, !notes.isEmpty, isExpanded {
                SubTextView(title: notes, color: .black)
                    .padding([.horizontal, .bottom])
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
        // Ensure the current day exists
        if let currentDay = currentDay {
            // Handle case when the repeated activity is marked as pending
            if reminder.status == .pending {
                // Remove the activity from the current day's activities
                currentDay.activities.removeAll { $0.id == reminder.id }
                currentDay.status = updateCurrentDayIfNeeded(with: .pending)
                
            } else {
                // Add the activity to the current day's activities if marked as complete
                let activityEmoji = ActivityEmoji(id: reminder.id, name: reminder.text, isSelected: false, colorHex: reminder.colorHex, startTime: reminder.startDate, complationTime: Date(), taskType: .reminder,notes: reminder.notes)
                if !currentDay.activities.contains(where: { $0.id == activityEmoji.id }) {
                    currentDay.activities.append(activityEmoji)
                }
                // Update the status of the current day if needed
                currentDay.status = updateCurrentDayIfNeeded(with: .complete)
                
            }
        } else {
            // Handle case when there is no `currentDay`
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
        if reminder.status == .complete {
            // Add the routine activity as an `ActivityEmoji`

            let actionActivity = ActivityEmoji(id: reminder.id, name: reminder.text, isSelected: false, colorHex: reminder.colorHex, startTime: reminder.startDate, complationTime: Date(), taskType: .reminder,notes: reminder.notes)
            newDay.activities.append(actionActivity)
        }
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
