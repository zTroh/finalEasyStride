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
    @Query(filter: ReminderDataModel.deletedItemsPredicate()) var deletedReminders: [ReminderDataModel]
       
    var body: some View {
        ContentUnavailableView(AppConstants.AppMessage.noActivity,
                               systemImage: AppConstants.IconNames.trashCan,
                               description: Text("Take your ass back! This screen is comimg soon!")
        )
    }
   
}

#Preview {
    DeletedTasksView()
}
