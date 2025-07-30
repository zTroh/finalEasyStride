//
//  ComplatedTasksView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 12/17/24.
//
import SwiftUI
import SwiftData

// MARK: - Deleted Tasks View
/// Displays and manages all deleted routines, reminders, spontaneous tasks, and categories.
struct DeletedTasksView: View {
    // MARK: - Environment
    @Environment(MainViewModel.self) private var mainVModel
    @Environment(SettingViewModel.self) private var settingVModel
    @Environment(\.modelContext) private var modelContext
    @Environment(\.presentationMode) var presentationMode
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true
    // MARK: - State
    @State private var deletedTasks: [ActivityTaskModel] = []
    @State private var reminders: [ActivityTaskModel] = []
    @State private var spontaneous: [ActivityTaskModel] = []
    @State private var routines: [RoutineDataModel] = []
    @State private var categories: [CategoryModel] = []
    @State private var isLoading = true
    @State private var alert: AppAlert?

    // MARK: - View Body
    var body: some View {
        NavigationStack {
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
                            routine: routine, activities: [], currentActivity: nil,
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
                        CategoryReminderView(
                            settingVModel: settingVModel,
                            reminder: item,
                            activities: [], modelController: modelContext,
                            showChecked: false,
                            mainVModel: mainVModel
                        )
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
                    
                    // Info row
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
        .navigationTitle("Delete")
        .navigationBarTitleDisplayMode(.inline)
        .customNavigationBarColor(titleColor: UIColor(settingVModel.selectedAccentColor))
        .task { await loadAllDeleted() }
        .reusableAlert($alert)
        .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    SubNavigationCloseButtonView(presentationMode: presentationMode, enableVibration: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor)
                    
                }
        }
    }
    }

    // MARK: - Helpers
    private var allItemsEmpty: Bool {
        routines.isEmpty && reminders.isEmpty && spontaneous.isEmpty && categories.isEmpty && deletedTasks.isEmpty
    }
    
    // MARK: - Data Loading
    /// Loads all deleted data from SwiftData with fault-tolerant fetches.
    @MainActor
    private func loadAllDeleted() async {
        isLoading = true

        let routines = try? modelContext.fetch(
            FetchDescriptor<RoutineDataModel>(predicate: RoutineDataModel.allDeleted())
        )

        let reminders = try? modelContext.fetch(
            FetchDescriptor<ActivityTaskModel>(predicate: ActivityTaskModel.allDeletedReminder())
        )

        let spontaneous = try? modelContext.fetch(
            FetchDescriptor<ActivityTaskModel>(predicate: ActivityTaskModel.allDeletedSpontaneous())
        )

        let deletedTasks = try? modelContext.fetch(
            FetchDescriptor<ActivityTaskModel>(predicate: ActivityTaskModel.allCurrentDayDeleted())
        )

        let categories = try? modelContext.fetch(
            FetchDescriptor<CategoryModel>(predicate: CategoryModel.allDeleted())
        )

        self.routines = routines ?? []
        self.reminders = reminders ?? []
        self.spontaneous = spontaneous ?? []
        self.deletedTasks = deletedTasks ?? []
        self.categories = categories ?? []

        isLoading = false
    }



    // MARK: - Swipe Buttons
    @ViewBuilder
    private func swipeButtons(deleteAction: @escaping () async -> Void, restoreAction: @escaping () async -> Void) -> some View {
        Button(role: .destructive) {
            withAnimation {
                if settingVModel.inAppHaptics {
                    triggerVibration(for: .impactOccurred)
                }
                Task {
                    await deleteAction()
                    await loadAllDeleted()
                }
            }
        } label: {
            HStack(spacing: AppConstants.Spacing.medium) {
                MainIconView(iconName: AppConstants.IconNames.trashCan)
                MidStringView(title: "Delete")
            }
        }

        Button {
            withAnimation {
                if settingVModel.inAppHaptics {
                    triggerVibration(for: .impactOccurred)
                }
                Task {
                    await restoreAction()
                    await loadAllDeleted()
                }
            }
        } label: {
            HStack(spacing: AppConstants.Spacing.medium) {
                MainIconView(iconName: AppConstants.IconNames.restore)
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

    // MARK: - Deletion + Restore Logic

    /// Deletes a routine and its associated activity for the current day, if it exists.
    @MainActor
    private func deleteRoutine(_ routine: RoutineDataModel) {
        // 1. Delete the routine object from the model context
        modelContext.delete(routine)
        
        // 2. Attempt to find today's activity associated with this routine
        if let currentActivity = routine.activityTaskModel?.first(where: { isSameDate(firstDate: $0.startDate) }) {
            // 3. If found, delete the matching activity task
            modelContext.delete(currentActivity)
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [currentActivity.id.uuidString])
            UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [currentActivity.id.uuidString])
        }
        
        // 4. Persist the changes
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }


    /// Restores a deleted routine and its associated current-day activity task.
    @MainActor
    private func restoreRoutine(_ routine: RoutineDataModel) {
        // 1. Mark the routine as not deleted
        routine.isDeleted = false
        routine.isDeletedString = DeleteRull.notDeleted.rawValue

        // 2. Look for today's associated ActivityTaskModel, if any
        if let currentActivity = routine.activityTaskModel?.first(where: { isSameDate(firstDate: $0.startDate) }) {
            // 3. Mark the found activity as not deleted
            currentActivity.isDeleted = false
            currentActivity.isDeletedString = DeleteRull.notDeleted.rawValue
            if notificationsEnabled {
                scheduleNotification(for: currentActivity, titlle: currentActivity.taskType ?? .routine)
            }
        }

        // 4. Persist the updated state
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }


    @MainActor
    private func deleteActivity(_ activity: ActivityTaskModel) {
        modelContext.delete(activity)
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [activity.id.uuidString])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [activity.id.uuidString])
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }

    @MainActor
    private func restoreActivity(_ activity: ActivityTaskModel) {
        activity.isDeleted = false
        activity.isDeletedString = DeleteRull.notDeleted.rawValue
        if notificationsEnabled {
            scheduleNotification(for: activity, titlle: activity.taskType ?? .routine)
        }
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }

    // MARK: - Delete Category Safely
    /// Safely deletes a category by:
    /// 1. Detaching it from all related tasks and routines.
    /// 2. Clearing reverse relationships to avoid stale references.
    /// 3. Deleting the category from the model context.
    /// 4. Handling any task cancellation requests.
    @MainActor
    private func deleteCategory(_ category: CategoryModel) {
        // Step 1: Detach category from associated ActivityTasks
        for task in category.activityTask ?? [] {
            // Remove this category from the task’s category array
            task.category?.removeAll { $0.id == category.id }

            // Check for cancellation to avoid wasting resources
            do {
                try Task.checkCancellation()
            } catch {
                print("❌ Task was cancelled during ActivityTask cleanup.")
                return
            }
        }

        // Step 2: Detach category from associated Routines
        for routine in category.routins ?? [] {
            // Remove this category from the routine’s category array
            routine.category?.removeAll { $0.id == category.id }

            // Check for cancellation again mid-loop
            do {
                try Task.checkCancellation()
            } catch {
                print("❌ Task was cancelled during Routine cleanup.")
                return
            }
        }

        // Step 3: Clear reverse links from the category to avoid memory leaks or invalid references
        category.activityTask = []
        category.routins = []

        // Step 4: Delete the category from the model context
        modelContext.delete(category)

        // Step 5: Persist changes to disk
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }


    @MainActor
    private func restoreCategory(_ category: CategoryModel) {
        category.isDeleted = false
        category.isDeletedString = DeleteRull.notDeleted.rawValue
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }
    // Usage in your scheduling function
    func scheduleNotification(for activity: ActivityTaskModel, titlle: TaskType) {
        // Assuming activity.startDate contains the date and activity.startTime contains the time
        guard let targetDate = Calendar.current.combine(date: activity.startDate, with: activity.startTime) else {
            print("Error combining date and time")
            return
        }

        let content = UNMutableNotificationContent()
        content.title = titlle.rawValue.uppercased()
        content.body = "\(activity.activityText)!"
        content.sound = .default

        let triggerDate = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: targetDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)

        let request = UNNotificationRequest(identifier: activity.id.uuidString, content: content, trigger: trigger)

        let center = UNUserNotificationCenter.current()
        center.add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error.localizedDescription)")
            } else {
                print("Notification scheduled for \(targetDate)")
            }
        }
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
            MainIconView(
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
