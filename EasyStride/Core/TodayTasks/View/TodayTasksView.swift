//
//  TodayTasksView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 12/17/24.
//

import SwiftUI
import SwiftData
struct TodayTasksView: View {
    @Query(filter: ReminderDataModel.currentPredicate()) private var reminders: [ReminderDataModel]
    //    @Query var routines: [RoutineDataModel]
    @Query(filter: RoutineDataModel.currentDayPredicate()) var routines: [RoutineDataModel]
    /// Tracks the currently selected day.
    @Query(filter: EasyStride.currentPredicate()) private var currentDay: [EasyStride]
    @Environment(\.modelContext) private  var modelContext: ModelContext
    
    var body: some View {
        ScrollView(.vertical,showsIndicators: false) {
            LazyVStack (alignment: .leading){
                Section(header: Text("Reminders")){
                    ForEach(reminders){ reminder in
//                        Text(reminder.activities.name)
                        Reminders(modelContext: modelContext, reminder: reminder, currentDay: currentDay.first)
                    }
                }
            }
        }
    }
}

fileprivate struct Reminders: View {
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    var modelContext: ModelContext
    let reminder: ReminderDataModel
    let currentDay: EasyStride?
    @State private var checkBoxSize: CGSize = .zero // Tracks the size of the CheckBoxIconView
    var body: some View {
            HStack{
                StatusIndicatorView(color: .purple)
                ReminderDetailsView(title: reminder.activities.name, status: reminder.status, date: reminder.date, time: reminder.time)
                CheckBoxIconView(iconName: reminder.status)
                    .checkBoxWithLottie(status: reminder.status, checkBoxSize: $checkBoxSize)
            }
            .activityBackgroundWithOverlay(resolvedColor: resolvedColor, strokeColor: resolvedColor, opacity: 9)
            .onTapGesture {
                toggleCompletion(for: reminder)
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

#Preview {
    TodayTasksView()
}
