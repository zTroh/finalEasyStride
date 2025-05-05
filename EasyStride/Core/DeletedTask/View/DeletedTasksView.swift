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
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(\.modelContext) private var modelContext: ModelContext
    @Query(filter: ActivityTaskModel.allCurrentDayDeleted()) private var deletedTasks: [ActivityTaskModel]
    @Query(filter: ActivityTaskModel.allDeletedReminder()) private var reminders: [ActivityTaskModel]
    @Query(filter: RoutineDataModel.allDeleted()) private var routines: [RoutineDataModel]
    var body: some View {
        ZStack {
            List {
                
            }
            .listStyle(.grouped)
            .scrollContentBackground(.hidden)
        }

    }
}

/// 📌 **Empty State View**
fileprivate struct EmptyStateView: View {
    let title: String
    let message: String
    let icon: String
    var body: some View {
        ContentUnavailableView(
            title,
            systemImage: icon,
            description: Text(message)
        )
    }
}

//#Preview {
//    DeletedTasksView()
//}
