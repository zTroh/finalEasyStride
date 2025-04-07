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
    let currentActivities: [ActivityTaskModel]
    @State private var checkBoxSize: CGSize = .zero // Tracks the size of the CheckBoxIconView
    @State private var isExpanded: Bool = false // Tracks whether the section is expanded
    var body: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
            VStack {
            HStack(spacing: AppConstants.Spacing.small) {
                StatusIndicatorView(color: AppConstants.Colors.reminder)
                ReminderDetailsView(title: reminder.activityText, note: reminder.notes, status: reminder.status, date: reminder.startDate, time: reminder.time,color: color, lineLimit: lineLimit)
                CheckBoxIconView(iconName: reminder.status)
                    .checkBoxWithLottie(status: reminder.status, checkBoxSize: $checkBoxSize)
                    .onTapGesture {
                        toggleCompletion(for: reminder)
                    }
            }
                if let category = reminder.category, category.count > 0  {
                    CateroyListView(categoryList: category)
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
        if reminder.status == .pending {
            if let currentActivities = currentActivities.first(where: { $0.id == reminder.id }) {
                modelContext.delete(currentActivities)
            }
            if let currentDay = currentDay {
                currentDay.status = updateCurrentDayIfNeeded(with: .pending)
            }
        } else {
            let newActivity = ActivityTaskModel(id: reminder.id, name: reminder.activityText, colorHex: reminder.colorHex, startTime: reminder.time ?? Date(), complationTime: Date(), taskType: .reminder,notes: reminder.notes,category: reminder.category)
            modelContext.insert(newActivity)
            if let currentDay = currentDay {
                currentDay.status = updateCurrentDayIfNeeded(with: .complete)
            } else {
                createNewCurrentDay(with: reminder.status)
            }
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
