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
            LazyVStack (alignment: .leading, spacing: AppConstants.Spacing.small){
               if let currentDay = currentDay.first, currentDay.activities.count > 0 {
                   Section(header: Text("Complated Activities")){
                       ForEach(currentDay.activities){ activity in
                           ActivityCellView(activity: activity, modelContext: modelContext, taskType: activity.taskType ?? .today, currentDay: currentDay, opacity: 9)
                       }
                   }
                }
            }
            .padding()
        }
    }
    // MARK: - Function to get Complete Reminders
    func getCompleteReminders(from reminders: [ReminderDataModel]) -> [ReminderDataModel] {
        return reminders
            .filter { $0.status == .complete }
            .sorted { $0.status.rawValue < $1.status.rawValue } // Sort by name in ascending order
    }
    // MARK: - Function to get Pending and Xmardown Reminders
    func getPendingAndXmardownReminders(from reminders: [ReminderDataModel]) -> [ReminderDataModel] {
        return reminders
            .filter { $0.status == .pending || $0.status == .xmardown } // Include both pending and xmardown statuses
            .sorted { $0.status.rawValue > $1.status.rawValue } // Sort by status (or any other attribute if needed)
    }
    
}

#Preview {
    TodayTasksView()
}
