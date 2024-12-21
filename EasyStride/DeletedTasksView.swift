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
    @Query var reminders: [ReminderDataModel]
    @Query var routines: [RoutineDataModel]
    var body: some View {
        VStack {
            
        }
    }
    
   
}

#Preview {
    DeletedTasksView()
}
