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
    @Query(filter: CategoryModel.allDeleted()) private var categories: [CategoryModel]
    private var tasksCount: Int { deletedTasks.count + reminders.count + routines.count + spontaneous.count + categories.count }
    @State private var timer: Timer?
    @State private var viewState: TodayTasksViewState = .idle
    @State private var redoActivity: ActivityTaskModel?
    @State private var redoRoutine: RoutineDataModel?
    @State private var redoCategory: CategoryModel?
    @State private var alert: AppAlert?
    var body: some View {
        ZStack(alignment: .bottom) {
            if tasksCount == 0 {
                EmptyStateView(
                    title: "No Deleted Iems",
                    message: "You haven't deleted any Items yet.",
                    icon: AppConstants.IconNames.trashCan
                )
            } else {
                List {
                    routinesView
                    remindersView
                    spontaneousView
                    categoriesSection
                    // This will delete in a tomorrow
                    EmptyStateView(
                        title: "Permanent Deletion",
                        message: "Items deleted will be permanently removed tomorrow. Restore anything you want to keep.",
                        icon: AppConstants.IconNames.urgent
                    )
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    
                }
                .listStyle(.grouped)
                .scrollContentBackground(.hidden)
            }
        }
        .reusableAlert($alert)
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
                                deleteActivity(task)
                            }} label: {
                                SettingSectionIconView(iconName: AppConstants.IconNames.trashCan)
                            }
                            Button {withAnimation{
                                triggerVibration(for: .impactOccurred)
                                restoreActivity(task)
                            } } label: {
                                HStack(spacing: AppConstants.Spacing.medium) {
                                    SettingSectionIconView(iconName: AppConstants.IconNames.restore)
                                    MidStringView(title: "Restore")
                                }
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
                            deleteActivity(reminder)
                        }} label: {
                            SettingSectionIconView(iconName: AppConstants.IconNames.trashCan)
                        }
                        Button {withAnimation{
                            triggerVibration(for: .impactOccurred)
                            restoreActivity(reminder)
                        } } label: {
                            HStack(spacing: AppConstants.Spacing.medium) {
                                SettingSectionIconView(iconName: AppConstants.IconNames.restore)
                                MidStringView(title: "Restore")
                            }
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
                            deleteRoutine(routine)
                        }} label: {
                            SettingSectionIconView(iconName: AppConstants.IconNames.trashCan)
                        }
                        Button {withAnimation{
                            triggerVibration(for: .impactOccurred)
                            restoreRoutine(routine)
                        } } label: {
                            HStack(spacing: AppConstants.Spacing.medium) {
                                SettingSectionIconView(iconName: AppConstants.IconNames.restore)
                                MidStringView(title: "Restore")
                            }
                        }
                        
                    }
                }
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
    private var categoriesSection: some View {
        Section(header: HeaderTitleView(title: "Categories", bold: true)) {
            // List each category with swipe-to-delete
            ForEach(categories) { category in
                CategoryCellsView(settingVModel: settingVModel, category: category)
                    .swipeActions {
                        Button(role: .destructive) {
                            withAnimation {
                                triggerVibration(for: .impactOccurred)
                                deleteCategory(category)
                            }
                        } label: {
                            SettingSectionIconView(iconName: AppConstants.IconNames.trashCan)
                        }
                        Button {withAnimation{
                            triggerVibration(for: .impactOccurred)
                            restoreCategory(category)
                        } } label: {
                            HStack(spacing: AppConstants.Spacing.medium) {
                                SettingSectionIconView(iconName: AppConstants.IconNames.restore)
                                MidStringView(title: "Restore")
                            }
                        
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
            
        }
    }
}
extension DeletedTasksView {
    
    private func deleteRoutine(_ routine: RoutineDataModel){

        alert = AppAlert(title: "Delete Routine", message: "Are you sure you want to delete this routine?", cancelText: "Cancel", actionText: "Delete", action: {
            if let activity = deletedTasks.first(where: { $0.id == routine.id })
                ?? deletedTasks.first(where: { $0.activityText == routine.activityText }) {
                redoActivity = activity
                modelContext.delete(activity)
            }
            redoRoutine = routine
            modelContext.delete(routine)
            saveContext(modelContext: modelContext)
        })
    }
    private func deleteActivity(_ reminder: ActivityTaskModel){
        redoActivity = reminder
        modelContext.delete(reminder)
        saveContext(modelContext: modelContext)
    }
    private func deleteCategory(_ category: CategoryModel){
        redoCategory = category
        modelContext.delete(category)
        saveContext(modelContext: modelContext)

    }
    private func restoreRoutine(_ routine: RoutineDataModel){
        if let activity = deletedTasks.first(where: { $0.id == routine.id })
            ?? deletedTasks.first(where: { $0.activityText == routine.activityText }) {
            activity.isDeleted = false
        }
        routine.isDeleted = false
        saveContext(modelContext: modelContext)
    }
    private func restoreActivity(_ activity: ActivityTaskModel){
        activity.isDeleted = false
        saveContext(modelContext: modelContext)
    }
    private func restoreCategory(_ category: CategoryModel){
        category.isDeleted = false
        saveContext(modelContext: modelContext)
    }

}
// MARK: - Category Cell View
/// A button styled as a colorful rounded rectangle representing a category.
fileprivate struct CategoryCellsView: View {
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    @State var settingVModel: SettingViewModel
    let category: CategoryModel
    var body: some View {
        HStack(spacing: AppConstants.Spacing.medium) {
            SettingSectionIconView(
                iconName: category.icon,
                color: noteMainItemColor()
            )
            CategoryTitleView(
                title: category.name,
                color: noteMainItemColor()
            )
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(fullBackgroundOpacity())
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        .contentShape(Rectangle()) // Expands the tap area
    }
    private var resolvedColor: Color {
        Color(hex: category.colorHex) ?? .gray
    }
    // MARK: - Background Logic
    private func fullBackgroundOpacity() -> Color {
        let isSystem = settingVModel.selectedBackgroundColor == .system
        let isDarkMode = colorScheme == .dark
        let isCustomDark = settingVModel.backgroundColor() == .dark

        // Case 1: System dark or custom dark → use resolved color with opacity
        if (isSystem && isDarkMode) || (!isSystem && isCustomDark) {
            return resolvedColor.opacity(AppConstants.OpacityTests.background)
        }

        // Case 2: System light or custom light → use notepad color
        return resolvedColor
    }
    private func noteMainItemColor() -> Color {
        let isSystem = settingVModel.selectedBackgroundColor == .system
        let isDark = isSystem ? colorScheme == .dark : settingVModel.backgroundColor() == .dark

        return isDark ? .white : getTextColor(for: resolvedColor)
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
