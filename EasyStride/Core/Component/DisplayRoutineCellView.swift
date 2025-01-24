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
//                    toggleCompletion(for: routine)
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
    
    private func toggleCompletion(for routine: RoutineDataModel) {
        withAnimation {
            triggerVibration(for: .impactOccurred)
            routine.status = (routine.status == .complete) ? .pending : .complete
            updateOrCreateCurrentDay(for: routine)
            saveContext()
        }
    }
    
    /// Updates the `currentDay` with the specified repeated activity.
    /// - Parameter repeated: The `RoutineDataModel` representing the repeated activity.
    private func updateOrCreateCurrentDay(for routine: RoutineDataModel) {
        // Ensure the current day exists
//        if routine.status == .pending {
//            if let currentActivities = currentActivities.first(where: { $0.id == routine.id }) {
//                modelContext.delete(currentActivities)
//            }
//            if let currentDay = currentDay {
//                currentDay.status = updateCurrentDayIfNeeded(with: .pending)
//            }
//        } else {
//            let newActivity = ActivityTaskModel(id: routine.id, name: routine.text, colorHex: routine.colorHex, startTime: routine.time ?? Date(), complationTime: Date(), daysOfWeek: routine.selectedDays, taskType: .routine,notes: routine.notes,category: routine.category)
//            modelContext.insert(newActivity)
//            if let currentDay = currentDay {
//                currentDay.status = updateCurrentDayIfNeeded(with: .complete)
//            } else {
//                createNewCurrentDay(with: routine.status)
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

