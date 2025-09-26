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
    @Environment(\.presentationMode) var presentationMode
    
    // MARK: - SwiftData Queries
    @Query(filter:  ActivityTaskModel.allCurrentDayDeleted(), sort: [SortDescriptor(\.startDate, order: .reverse)], animation: .spring) private var deletedTasks: [ActivityTaskModel]
    
    @Query(filter:  ActivityTaskModel.allDeletedReminder(), sort: [SortDescriptor(\.startDate, order: .reverse)], animation: .spring) private var reminders: [ActivityTaskModel]
    
    @Query(filter:  ActivityTaskModel.allDeletedSpontaneous(), sort: [SortDescriptor(\.startDate, order: .reverse)], animation: .spring) private var spontaneous: [ActivityTaskModel]
    
    @Query(filter:  RoutineDataModel.allDeleted(), sort: [SortDescriptor(\.startDate, order: .reverse)], animation: .spring) private var routines: [RoutineDataModel]
    
    @Query(filter:  CategoryModel.allDeleted(), sort: [SortDescriptor(\.startDate, order: .reverse)], animation: .spring) private var categories: [CategoryModel]
    
    // MARK: - Bindings
    @Bindable var mainVModel: MainViewModel
    @Bindable var settingVModel: SettingViewModel
    @Bindable var historyVModel: HistoryViewModel
    
    // MARK: - Properties
    var currentDay: EasyStride?
    var colorScheme: ColorScheme
    var modelContext: ModelContext
    var notificationsEnabled: Bool
    let activities: [ActivityTaskModel]
    
    // MARK: - State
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
                            .padding(.bottom, AppConstants.Spacing.small)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                swipeButtons(showDeleteButton: false,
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
                            .padding(.bottom, AppConstants.Spacing.small)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                swipeButtons(showDeleteButton: false,
                                             deleteAction: { deleteActivity(item) },
                                             restoreAction: { restoreActivity(item) }
                                )
                            }
                        }
                        
                        section("Spontaneous", spontaneous) { item in
                            CategoryComplatedCellView(settingVModel: settingVModel, activity: item)
                                .padding(.bottom, AppConstants.Spacing.small)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    swipeButtons(showDeleteButton: false,
                                                 deleteAction: { deleteActivity(item) },
                                                 restoreAction: { restoreActivity(item) }
                                    )
                                }
                        }
                        
                        section("Categories", categories) { category in
                            CategoryCellsView(settingVModel: settingVModel, category: category)
                                .padding(.bottom, AppConstants.Spacing.small)
                                .swipeActions {
                                    swipeButtons( showDeleteButton: false,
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
                        .listRowInsets(.init(top: AppConstants.Spacing.small, leading: 16, bottom: 0, trailing: 16))
                        
                        
                    }
                    .listStyle(.grouped)
                    .scrollContentBackground(.hidden)
                    .contentMargins(.top, AppConstants.Padding.small) // Removes top margin
                    
                }
            }
            .navigationTitle("Deleted Tasks")
            .navigationBarTitleDisplayMode(.inline)
            .customNavigationBarColor(titleColor: UIColor(settingVModel.selectedAccentColor))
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
    
    // MARK: - Swipe Buttons
    @ViewBuilder
    private func swipeButtons(showDeleteButton: Bool = true, deleteAction: @escaping ()  -> Void, restoreAction: @escaping ()  -> Void) -> some View {
        if showDeleteButton {
            Button(role: .destructive) {
                withAnimation {
                    if settingVModel.inAppHaptics {
                        triggerVibration(for: .impactOccurred)
                    }
                    
                    deleteAction()
                    
                }
            } label: {
                VStack(spacing: AppConstants.Spacing.medium) {
                    MainIconView(iconName: AppConstants.IconNames.trashCan)
                    DefaultTextView(title: "Delete")
                }
            }
        }
        Button {
            withAnimation {
                if settingVModel.inAppHaptics {
                    triggerVibration(for: .impactOccurred)
                }
                
                restoreAction()
                
            }
        } label: {
            VStack(spacing: AppConstants.Spacing.medium) {
                MainIconView(iconName: AppConstants.IconNames.restore)
                DefaultTextView(title: "Restore")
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
                HeaderTextView(title: title, bold: true)
                ForEach(data) { item in content(item) }
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
    
    //    // MARK: - Deletion + Restore Logic
    //
    //    /// Deletes a routine and its associated activity for the current day, if it exists.
    @MainActor
    private func deleteRoutine(_ routine: RoutineDataModel) {
//        // 1. Delete the routine object from the model context
//        modelContext.delete(routine)
//        
//        if let allActivities = routine.activityTaskModel {
//            for allActivity in allActivities {
//                modelContext.delete(allActivity)
//            }
//        }
//        
//        // 4. Persist the changes
//        attemptSaveContext(context: modelContext) {  generatedAlert in
//            alert = generatedAlert
//        }
    }
    
    
    /// Restores a deleted routine and its associated current-day activity task.
    
    private func restoreRoutine(_ routine: RoutineDataModel) {
		let userDefaults = UserDefaults.standard
		let currentDate = Date()
		let calendar = Calendar.current
		if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
		   calendar.isDate(lastSavedDate, inSameDayAs: currentDate) && currentDay != nil {

			// 1. Mark the routine as not deleted
			routine.isDeleted = false
			routine.isDeletedString = DeleteRull.notDeleted.rawValue

			if let allActivities = routine.activityTaskModel {
				for allActivity in allActivities {
					allActivity.isDeletedString = DeleteRull.notDeleted.rawValue
					allActivity.isDeleted = false

					if notificationsEnabled {
						scheduleNotification(
							for: allActivity,
							title: allActivity.taskType ?? .routine
						)
					}
				}
			}
		} else {
			Task {
				let bgManager = BackgroundManger(
					modelContainer: modelContext.container
				)
				await bgManager.deduplicateTodayRoutineTasks()
			}
		}

        // 4. Persist the updated state
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }
    
    
    
    private func deleteActivity(_ activity: ActivityTaskModel) {
//        modelContext.delete(activity)
//        removeNotification(for: activity.id)
//        attemptSaveContext(context: modelContext) {  generatedAlert in
//            alert = generatedAlert
//        }
    }
    
    
    private func restoreActivity(_ activity: ActivityTaskModel) {
		let userDefaults = UserDefaults.standard
		let currentDate = Date()
		let calendar = Calendar.current
		if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
		   calendar.isDate(lastSavedDate, inSameDayAs: currentDate) && currentDay != nil {

			activity.isDeleted = false
			activity.isDeletedString = DeleteRull.notDeleted.rawValue
			if notificationsEnabled {
				scheduleNotification(
					for: activity,
					title: activity.taskType ?? .routine
				)
			}
		} else {
			Task {
				let bgManager = BackgroundManger(
					modelContainer: modelContext.container
				)
				await bgManager.deduplicateTodayRoutineTasks()
			}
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
    
    private func deleteCategory(_ category: CategoryModel) {
//        // Step 1: Detach category from associated ActivityTasks
//        for task in category.activityTask ?? [] {
//            // Remove this category from the task’s category array
//            task.category?.removeAll { $0.id == category.id }
//            
//            // Check for cancellation to avoid wasting resources
//            do {
//                try Task.checkCancellation()
//            } catch {
//                print("❌ Task was cancelled during ActivityTask cleanup.")
//                return
//            }
//        }
//        
//        // Step 2: Detach category from associated Routines
//        for routine in category.routins ?? [] {
//            // Remove this category from the routine’s category array
//            routine.category?.removeAll { $0.id == category.id }
//            
//            // Check for cancellation again mid-loop
//            do {
//                try Task.checkCancellation()
//            } catch {
//                print("❌ Task was cancelled during Routine cleanup.")
//                return
//            }
//        }
//        
//        // Step 3: Clear reverse links from the category to avoid memory leaks or invalid references
//        category.activityTask = []
//        category.routins = []
//        
//        // Step 4: Delete the category from the model context
//        modelContext.delete(category)
//        
//        // Step 5: Persist changes to disk
//        attemptSaveContext(context: modelContext) {  generatedAlert in
//            alert = generatedAlert
//        }
    }
    
    
    
    private func restoreCategory(_ category: CategoryModel) {
		let userDefaults = UserDefaults.standard
		let currentDate = Date()
		let calendar = Calendar.current
		if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
		   calendar.isDate(lastSavedDate, inSameDayAs: currentDate) && currentDay != nil {

			category.isDeleted = false
			category.isDeletedString = DeleteRull.notDeleted.rawValue
		} else {
			Task {
				let bgManager = BackgroundManger(
					modelContainer: modelContext.container
				)
				await bgManager.deduplicateTodayRoutineTasks()
			}
		}
		attemptSaveContext(context: modelContext) {  generatedAlert in
			alert = generatedAlert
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
                color: getTextColor(for: resolvedColor(for: category.colorHex))
            )
            CategoryTitleView(
                title: category.name,
                color: getTextColor(for: resolvedColor(for: category.colorHex))
            )
        }
        .padding(AppConstants.Spacing.small)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(resolvedColor(for: category.colorHex))
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        .contentShape(Rectangle()) // Expands the tap area
        .listRowInsets(.init(top: AppConstants.Spacing.small, leading: 16, bottom: 0, trailing: 16))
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
