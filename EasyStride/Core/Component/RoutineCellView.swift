//
//  RoutineCellView.swift
//  EasyStride
//
//  Created by Zlanny on 1/2/25.
//

import SwiftUI
import SwiftData

struct RoutineCellView: View {
    let routine: RoutineDataModel
    let currentDay: EasyStride?
    var opacity: Double = AppConstants.OpacityTests.background
    var color = Color.white
    var lineLimit: Bool = false
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    var modelContext: ModelContext
    let currentActivities: [ActivityTaskModel]
    @State private var checkBoxSize: CGSize = .zero
    @State private var isExpanded: Bool = false // Tracks whether the section is expanded
    let endDate: Date?
    var body: some View {
        VStack (alignment: .leading, spacing: AppConstants.Spacing.small){
            VStack {
            HStack {
                StatusIndicatorView(color: .green)
                RoutineDetailsView(title: routine.activityText, note: routine.notes, status: routine.status, selectedDays: routine.selectedDays, time: routine.time, endDate: endDate, lineLimit: lineLimit, color: color)
                CheckBoxIconView(iconName: routine.status)
                    .checkBoxWithLottie(status: routine.status, checkBoxSize: $checkBoxSize)
                    .onTapGesture {
                        toggleCompletion(for: routine)
                    }
            }
                if let category = routine.category, category.count > 0  {
                    CateroyListView(categoryList: category)
                }
        }
            .activityBackgroundWithOverlay(resolvedColor: resolvedColor, strokeColor: resolvedColor, opacity: opacity)
            if let notes = routine.notes, !notes.isEmpty, isExpanded {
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
        if routine.status == .pending {
            if let currentActivities = currentActivities.first(where: { $0.id == routine.id }) {
                modelContext.delete(currentActivities)
            }
            if let currentDay = currentDay {
                currentDay.status = updateCurrentDayIfNeeded(with: .pending)
            }
        } else {
            let newActivity = ActivityTaskModel(id: routine.id, name: routine.activityText, colorHex: routine.colorHex, startTime: routine.time ?? Date(), complationTime: Date(), daysOfWeek: routine.selectedDays, taskType: .routine,notes: routine.notes,category: routine.category)
            modelContext.insert(newActivity)
            if let currentDay = currentDay {
                currentDay.status = updateCurrentDayIfNeeded(with: .complete)
            } else {
                createNewCurrentDay(with: routine.status)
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
