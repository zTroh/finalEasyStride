//
//  DisplayRoutineCellView.swift
//  EasyStride
//
//  Created by Zlanny on 1/17/25.
//

import SwiftUI
import SwiftData

struct DisplayRoutineCellView: View {
    let routine: RoutineDataModel
    let currentDay: EasyStride?
    var opacity: Double = AppConstants.OpacityTests.background
    var color = Color.white
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    var modelContext: ModelContext
    @State private var checkBoxSize: CGSize = .zero
    @State private var isExpanded: Bool = false // Tracks whether the section is expanded
    var body: some View {
            HStack {
                StatusIndicatorView(color: .green)
                RoutineDetailsView(title: routine.text, note: routine.notes, status: routine.status, selectedDays: routine.selectedDays, time: routine.time, lineLimit: true, color: color)
                CheckBoxIconView(iconName: routine.status)
                    .checkBoxWithLottie(status: routine.status, checkBoxSize: $checkBoxSize)
                    .onTapGesture {
                        toggleCompletion(for: routine)
                    }
            }
            .activityBackgroundWithOverlay(resolvedColor: resolvedColor, strokeColor: resolvedColor, opacity: opacity)
        .cornerRadius(AppConstants.Sizes.cornerRadius)
    }
    private var resolvedColor: Color {
        Color(hex: routine.colorHex) ?? .gray
    }

    private func toggleCompletion(for routine: RoutineDataModel) {
        withAnimation {
            triggerVibration(for: .impactOccurred)
            routine.status = (routine.status == .complete) ? .pending : .complete
            updateOrCreateCurrentDay(for: routine)
            saveContext()
        }
    }

    /// Updates the `currentDay` with the specified repeated activity.
    /// - Parameter repeated: The `RoutineDataModel` representing the routine activity.
    private func updateOrCreateCurrentDay(for routine: RoutineDataModel) {
        // Ensure the current day exists
        if let currentDay = currentDay {
            // Handle case when the repeated activity is marked as pending
            if routine.status == .pending {
                // Remove the activity from the current day's activities
                currentDay.activities.removeAll { $0.id == routine.id }
                currentDay.status = updateCurrentDayIfNeeded(with: .pending)
                
            } else {
                // Add the activity to the current day's activities if marked as complete
                let activityEmoji = ActivityEmoji(id: routine.id, name: routine.text, isSelected: false, colorHex: routine.colorHex, startTime: routine.startDate, complationTime: Date(), daysOfWeek: routine.selectedDays, taskType: .routine,notes: routine.notes)
                if !currentDay.activities.contains(where: { $0.id == activityEmoji.id }) {
                    currentDay.activities.append(activityEmoji)
                }
                // Update the status of the current day if needed
                currentDay.status = updateCurrentDayIfNeeded(with: .complete)
                
            }
        } else {
            // Handle case when there is no `currentDay`
            createNewCurrentDay(with: routine)
        }
    }

    /// Creates a new `EasyStride` instance for the current day with the given routine activity.
    /// - Parameter routine: The `RoutineDataModel` representing the repeated activity.
    private func createNewCurrentDay(with routine: RoutineDataModel) {
        // Get the current date
        let currentDate = Date()
        
        // Create a new `EasyStride` instance
        let newDay = EasyStride(
            date: currentDate,
            dayOfMonth: Calendar.current.component(.day, from: currentDate),
            status: updateCurrentDayIfNeeded(with: routine.status),
            dateMarked: currentDate
        )
        if routine.status == .complete {
            // Add the routine activity as an `ActivityEmoji`

            let actionActivity = ActivityEmoji(id: routine.id, name: routine.text, isSelected: false, colorHex: routine.colorHex, startTime: routine.startDate, complationTime: Date(), daysOfWeek: routine.selectedDays, taskType: .routine,notes: routine.notes)
            newDay.activities.append(actionActivity)
        }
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

