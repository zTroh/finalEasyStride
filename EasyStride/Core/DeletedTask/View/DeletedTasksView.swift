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
    @Query(filter: ActivityTaskModel.allDeletedSpontaneous()) private var spontaneous: [ActivityTaskModel]
    @Query(filter: RoutineDataModel.allDeleted()) private var routines: [RoutineDataModel]
    private var tasksCount: Int { deletedTasks.count + reminders.count + routines.count + spontaneous.count }
    var body: some View {
        ZStack(alignment: .bottom) {
            if tasksCount == 0 {
                EmptyStateView(
                    title: "No Deleted Tasks",
                    message: "You haven't deleted any tasks yet.",
                    icon: AppConstants.IconNames.trashCan
                )
            } else {
                List {
                    routinesView
                    remindersView
                    spontaneousView
                    // This will delete in a tomorrow
                    EmptyStateView(
                        title: "Permanent Deletion",
                        message: "Tasks will be permanently removed tomorrow. Restore anything you want to keep.",
                        icon: AppConstants.IconNames.urgent
                    )
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                }
                .listStyle(.grouped)
                .scrollContentBackground(.hidden)
            }
        }
    }
}

extension DeletedTasksView {
    private var spontaneousView: some View {
        Group {
            if !spontaneous.isEmpty {
                HeaderTitleView(title: "Spontaneous", bold: true)
                ForEach(spontaneous, id: \.self) { task in
                    CategoryComplatedCellView(settingVModel: settingVModel, activity: task)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) { withAnimation {
                                triggerVibration(for: .impactOccurred)
//                                deleteActivity(activity)
                            }} label: {
                                SettingSectionIconView(iconName: AppConstants.IconNames.trashCan)
                            }
                            Button {withAnimation{
                                triggerVibration(for: .impactOccurred)
//                                editActivity(activity)
                            } } label: {
                                    SettingSectionIconView(iconName: AppConstants.IconNames.restore)
                                }
                        }
                }
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
    private var remindersView: some View {
        Group {
            if !reminders.isEmpty {
                HeaderTitleView(title: "Reminders", bold: true)

                ForEach(reminders, id: \.self) { reminder in
                    CategoryReminderView(
                        settingVModel: settingVModel,
                        reminder: reminder,
                        modelController: modelContext,
                        mainVModel: mainVModel
                    )
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) { withAnimation {
                            triggerVibration(for: .impactOccurred)
//                                deleteActivity(activity)
                        }} label: {
                            SettingSectionIconView(iconName: AppConstants.IconNames.trashCan)
                        }
                        Button {withAnimation{
                            triggerVibration(for: .impactOccurred)
//                                editActivity(activity)
                        } } label: {
                                SettingSectionIconView(iconName: AppConstants.IconNames.restore)
                            }
                    }
                }
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
    private var routinesView: some View {
        Group {
            if !routines.isEmpty {
                HeaderTitleView(title: "Routines", bold: true)

                ForEach(routines, id: \.self) { routine in
                    CategoryRoutineView(
                        settingVModel: settingVModel,
                        routine: routine,
                        modelController: modelContext,
                        mainVModel: mainVModel
                    )
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) { withAnimation {
                            triggerVibration(for: .impactOccurred)
//                                deleteActivity(activity)
                        }} label: {
                            SettingSectionIconView(iconName: AppConstants.IconNames.trashCan)
                        }
                        Button {withAnimation{
                            triggerVibration(for: .impactOccurred)
//                                editActivity(activity)
                        } } label: {
                                SettingSectionIconView(iconName: AppConstants.IconNames.restore)
                            }
                    
                    }
                }
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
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
