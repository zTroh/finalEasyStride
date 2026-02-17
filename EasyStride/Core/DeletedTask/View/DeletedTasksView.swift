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

	private var currentActivities: [ActivityTaskModel] { mainVModel.todayActivities ?? [] }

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
                                             deleteAction: { },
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
                                             deleteAction: {  },
                                             restoreAction: { restoreActivity(item) }
                                )
                            }
                        }
                        
                        section("Spontaneous", spontaneous) { item in
                            CategoryComplatedCellView(settingVModel: settingVModel, activity: item)
                                .padding(.bottom, AppConstants.Spacing.small)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    swipeButtons(showDeleteButton: false,
                                                 deleteAction: {  },
                                                 restoreAction: { restoreActivity(item) }
                                    )
                                }
                        }
                        
                        section("Categories", categories) { category in
                            CategoryCellsView(settingVModel: settingVModel, category: category)
                                .padding(.bottom, AppConstants.Spacing.small)
                                .swipeActions {
                                    swipeButtons( showDeleteButton: false,
                                                  deleteAction: {  },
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
				mainVModel.fetchCurrentDayActivity(modelContext: modelContext)
				updateOrCreateCurrentDay()
            }
        } label: {
            VStack(spacing: AppConstants.Spacing.medium) {
                MainIconView(iconName: AppConstants.IconNames.restore)
                DefaultTextView(title: "Restore")
            }
        }
    }
	private func updateOrCreateCurrentDay() {
		let userDefaults = UserDefaults.standard
		let currentDate = Date()
		let calendar = Calendar.current

		if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
		   calendar.isDate(lastSavedDate, inSameDayAs: currentDate) && mainVModel.dayStatus != nil {
			let status = evaluateCompletionStatus(for: currentActivities)
			mainVModel.dayStatus?.status = status
			mainVModel.dayStatus?.stateString = status == .none ? "None" : status.rawValue.capitalized
		} else {
			createNewCurrentDay(activities: currentActivities, modelContext: modelContext) { newEasyDay in
				mainVModel.dayStatus = newEasyDay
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

    private func restoreRoutine(_ routine: RoutineDataModel) {
		let userDefaults = UserDefaults.standard
		let currentDate = Date()
		let calendar = Calendar.current
		if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
		   calendar.isDate(lastSavedDate, inSameDayAs: currentDate) {
			// Mark the routine as not deleted
			routine.isDeleted = false
			routine.isDeletedString = DeleteRull.notDeleted.rawValue

			if let allActivities = routine.activityTaskModel {
				for allActivity in allActivities {
					if !isDateOder(firstDate: allActivity.startDate) {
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
			}
		} else {
			// Not the same day (or no currentDay) — hard delete from SwiftData
			// Delete only activities that start today, then delete the routine itself
			alert = AppAlert(
				title: "Cannot restore",
				message: "You trying to restore a routine that date has already passed. this activity will not be restored.",
				cancelText: "Okay"
			)
			if let allActivities = routine.activityTaskModel {
				for allActivity in allActivities {
					if calendar.isDate(allActivity.startDate, inSameDayAs: currentDate) {
						modelContext.delete(allActivity)
					}
				}
			}
			modelContext.delete(routine)
			Task {
				let bgManager = BackgroundManger(
					modelContainer: modelContext.container
				)
				await bgManager.cleanUpOldActivityTasks()
			}
		}
		// Persist the updated state
		attemptSaveContext(context: modelContext) { generatedAlert in
			alert = generatedAlert
		}
    }
    
    private func restoreActivity(_ activity: ActivityTaskModel) {
		let userDefaults = UserDefaults.standard
		let currentDate = Date()
		let calendar = Calendar.current

		if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
		   calendar.isDate(lastSavedDate, inSameDayAs: currentDate) {
			activity.isDeleted = false
			activity.isDeletedString = DeleteRull.notDeleted.rawValue
			if notificationsEnabled {
				scheduleNotification(
					for: activity,
					title: activity.taskType ?? .routine
				)
			}
		} else {
			alert = AppAlert(
				title: "Cannot restore",
				message: "You trying to restore an activity that date has already passed. this activity will not be restored.",
				cancelText: "Okay"
			)
			modelContext.delete(activity)
			Task {
				let bgManager = BackgroundManger(
					modelContainer: modelContext.container
				)
				await bgManager.cleanUpOldActivityTasks()
			}
		}
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }
    
    private func restoreCategory(_ category: CategoryModel) {
		let userDefaults = UserDefaults.standard
		let currentDate = Date()
		let calendar = Calendar.current

		if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
		   calendar.isDate(lastSavedDate, inSameDayAs: currentDate) {
			category.isDeleted = false
			category.isDeletedString = DeleteRull.notDeleted.rawValue
		} else {
			alert = AppAlert(
				title: "Cannot restore",
				message: "You trying to restore an category that date has already passed. this activity will not be restored.",
				cancelText: "Okay"
			)
			modelContext.delete(category)
			Task {
				let bgManager = BackgroundManger(
					modelContainer: modelContext.container
				)
				await bgManager.cleanUpOldActivityTasks()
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

