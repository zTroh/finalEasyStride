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
                        ReminderCellView(reminder: reminder, currentDay: currentDay.first, opacity: 9, modelContext: modelContext)
                    }
                }
                Section(header: Text("Routines")){
                    ForEach(routines){ routine in
                        RoutineCellView(routine: routine, currentDay: currentDay.first, opacity: 9, modelContext: modelContext)
                    }
                }
            }
        }
    }
}

#Preview {
    TodayTasksView()
}
