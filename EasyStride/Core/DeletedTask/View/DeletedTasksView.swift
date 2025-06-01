//
//  ComplatedTasksView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 12/17/24.
//
import SwiftUI
import SwiftData

struct DeletedTasksView: View {
    @Environment(MainViewModel.self) private var mainVModel
    @Environment(SettingViewModel.self) private var settingVModel
    @Environment(\.modelContext) private var modelContext
    
    @State private var deletedTasks: [ActivityTaskModel] = []
    @State private var reminders: [ActivityTaskModel] = []
    @State private var spontaneous: [ActivityTaskModel] = []
    @State private var routines: [RoutineDataModel] = []
    @State private var categories: [CategoryModel] = []
    @State private var isLoading = true
    @State private var alert: AppAlert?
    
    var body: some View {
        ZStack(alignment: .bottom) {
            if allItemsEmpty {
                EmptyStateView(
                    title: "No Deleted Items",
                    message: "You haven't deleted any items yet.",
                    icon: AppConstants.IconNames.trashCan
                )
            } else {
                List {
                    section("Routines", routines) { routine in
                        CategoryRoutineView(
                            settingVModel: settingVModel,
                            routine: routine,
                            modelController: modelContext,
                            mainVModel: mainVModel
                        )
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            swipeButtons(
                                deleteAction: { deleteRoutine(routine) },
                                restoreAction: { restoreRoutine(routine) }
                            )
                        }
                    }
                    
                    section("Reminders", reminders) { item in
                        CategoryReminderView(settingVModel: settingVModel, reminder: item, modelController: modelContext, mainVModel: mainVModel)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                swipeButtons(
                                    deleteAction: { deleteActivity(item) },
                                    restoreAction: { restoreActivity(item) }
                                )
                            }
                    }
                    
                    section("Spontaneous", spontaneous) { item in
                        CategoryComplatedCellView(settingVModel: settingVModel, activity: item)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                swipeButtons(
                                    deleteAction: { deleteActivity(item) },
                                    restoreAction: { restoreActivity(item) }
                                )
                            }
                    }
                    
                    section("Categories", categories) { category in
                        CategoryCellsView(settingVModel: settingVModel, category: category)
                            .swipeActions {
                                swipeButtons(
                                    deleteAction: { deleteCategory(category) },
                                    restoreAction: { restoreCategory(category) }
                                )
                            }
                    }
                    
                    EmptyStateView(
                        title: "Permanent Deletion",
                        message: "Items will be permanently removed tomorrow.",
                        icon: AppConstants.IconNames.urgent
                    )
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }
                .listStyle(.grouped)
                .scrollContentBackground(.hidden)
            }
        }
        .task { await loadAllDeleted() }
        .reusableAlert($alert)
    }
    
    private var allItemsEmpty: Bool {
        routines.isEmpty && reminders.isEmpty && spontaneous.isEmpty && categories.isEmpty && deletedTasks.isEmpty
    }
    
    // MARK: - Load Deleted Items
    @MainActor
    private func loadAllDeleted() async {
        isLoading = true
        do {
            let routines = try modelContext.fetch(FetchDescriptor<RoutineDataModel>(predicate: RoutineDataModel.allDeleted()))
            let reminders = try modelContext.fetch(FetchDescriptor<ActivityTaskModel>(predicate: ActivityTaskModel.allDeletedReminder()))
            let spontaneous = try modelContext.fetch(FetchDescriptor<ActivityTaskModel>(predicate: ActivityTaskModel.allDeletedSpontaneous()))
            let deletedTasks = try modelContext.fetch(FetchDescriptor<ActivityTaskModel>(predicate: ActivityTaskModel.allCurrentDayDeleted()))
            let categories = try modelContext.fetch(FetchDescriptor<CategoryModel>(predicate: CategoryModel.allDeleted()))
            
            self.routines = routines
            self.reminders = reminders
            self.spontaneous = spontaneous
            self.deletedTasks = deletedTasks
            self.categories = categories
        } catch {
            print("❌ Error loading deleted items: \(error.localizedDescription)")
        }
        isLoading = false
    }
    
    // MARK: - Swipe Helpers
    @ViewBuilder
    private func swipeButtons(deleteAction: @escaping () async -> Void, restoreAction: @escaping () async -> Void) -> some View {
        Button(role: .destructive) {
            withAnimation {
                triggerVibration(for: .impactOccurred)
                Task {
                    await deleteAction()
                    await loadAllDeleted()
                }
            }
        } label: {
            SettingSectionIconView(iconName: AppConstants.IconNames.trashCan)
        }
        
        Button {
            withAnimation {
                triggerVibration(for: .impactOccurred)
                Task {
                    await restoreAction()
                    await loadAllDeleted()
                }
            }
        } label: {
            HStack(spacing: AppConstants.Spacing.medium) {
                SettingSectionIconView(iconName: AppConstants.IconNames.restore)
                MidStringView(title: "Restore")
            }
        }
    }
    
    // MARK: - Section Builder
    private func section<T: Identifiable, Content: View>(
        _ title: String,
        _ data: [T],
        @ViewBuilder content: @escaping (T) -> Content
    ) -> some View {
        Group {
            if !data.isEmpty {
                HeaderTitleView(title: title, bold: true)
                ForEach(data) { item in content(item) }
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
    
    // MARK: - Delete & Restore
    @MainActor
    private func deleteRoutine(_ routine: RoutineDataModel) {
        modelContext.delete(routine)
        saveContext(modelContext: modelContext)
    }
    
    @MainActor
    private func restoreRoutine(_ routine: RoutineDataModel) {
        routine.isDeleted = false
        routine.isDeletedString = DeleteRull.notDeleted.rawValue
        saveContext(modelContext: modelContext)
    }
    
    @MainActor
    private func deleteActivity(_ activity: ActivityTaskModel) {
        modelContext.delete(activity)
        saveContext(modelContext: modelContext)
    }
    
    @MainActor
    private func restoreActivity(_ activity: ActivityTaskModel) {
        activity.isDeleted = false
        activity.isDeletedString = DeleteRull.notDeleted.rawValue
        saveContext(modelContext: modelContext)
    }
    
    /// Deletes a category safely by removing all links from associated tasks and routines,
    /// then deletes the category itself from the context.
    @MainActor
    private func deleteCategory(_ category: CategoryModel) {
        // 1. Remove this category from all related ActivityTasks
        for task in category.activityTask ?? [] {
            // Remove this category from the task's category array
            task.category?.removeAll(where: { $0.id == category.id })
        }
        
        // 2. Remove this category from all related Routines
        for routine in category.routins ?? [] {
            // Remove this category from the routine's category array
            routine.category?.removeAll(where: { $0.id == category.id })
        }

        // 3. Also clear the reverse relationships to avoid stale in-memory links
        category.activityTask = []
        category.routins = []

        // 4. Delete the category from the model context
        modelContext.delete(category)

        // 5. Save all changes once to persist the clean state
        saveContext(modelContext: modelContext)
    }

    
    
    @MainActor
    private func restoreCategory(_ category: CategoryModel) {
        category.isDeleted = false
        category.isDeletedString = DeleteRull.notDeleted.rawValue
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
