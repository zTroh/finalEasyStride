//
//  ComplatedTasksView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 12/17/24.
//

import SwiftUI
import Combine
import SwiftData

struct DeletedTasksView: View {
    // Fetch deleted items for each model
    @Query(filter: RoutineDataModel.deletedItemsPredicate()) var deletedRoutines: [RoutineDataModel]
    @Query(filter: EasyStride.deletedItemsPredicate()) var deletedEasyStride: [EasyStride]
    @Query(filter: ReminderDataModel.deletedItemsPredicate()) var deletedReminders: [ReminderDataModel]
       
    var body: some View {
        List {

            ForEach(deletedReminders) { reminder in
                Text("\(reminder.activities.name)")
            }
            ForEach(deletedRoutines) { routine in
                Text("\(routine.title.name)")
            }
        }
    }
    
   
}

#Preview {
    DeletedTasksView()
}
