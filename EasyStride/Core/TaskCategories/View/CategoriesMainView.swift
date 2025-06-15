//
//  CategoriesMainView.swift
//  EasyStride
//
//  Created by Zlanny on 4/21/25.
//
import SwiftUI
import SwiftData

/// Displays all the activities (reminders, routines, spontaneous) associated with a category,
/// and allows user to remove the category from each item or restore it via an undo action.
struct CategoriesMainView: View {
    // MARK: - Environment Dependencies
    @Environment(MainViewModel.self) private var mainVModel
    @Environment(SettingViewModel.self) private var settingVModel
    @Environment(\.modelContext) private var modelContext

    // MARK: - State for Activities Grouped by Type
    @State private var reminders: [ActivityTaskModel] = []
    @State private var spontaneous: [ActivityTaskModel] = []
    @State private var routines: [RoutineDataModel] = []

    // MARK: - Undo System State
    @State private var viewState: TodayTasksViewState = .idle         // Tracks whether redo button should show
    @State private var redoItem: ActivityTaskModel? = nil             // Stores the last item removed
    @State private var redoTimer: Timer? = nil                        // Timer to auto-hide redo after timeout
    @State private var alert: AppAlert?
    // MARK: - Passed-in Category
    @Bindable var category: CategoryModel                             // The category being viewed

    // MARK: - View Body
    var body: some View {
        ZStack(alignment: .bottom) {
            List {
                remindersView
                routinesView
                spontaneousView
                emptyState
            }
            .listStyle(.grouped)
            .scrollContentBackground(.hidden)

            // Redo (Undo) Button
            RedoButtonView(viewState: $viewState, timer: $redoTimer) {
                if settingVModel.inAppHaptics {
                    triggerVibration(for: .impactOccurred)
                }
                undoDelete()
            }
        }
        .onAppear {
            // Load the activities associated with the category
            getRoutines()
            getSpontaneousTasks()
            getReminders()
        }
        .toolbar {
            // Shows category icon and name in the center of navigation bar
            ToolbarItem(placement: .principal) {
                HStack(spacing: AppConstants.Spacing.small) {
                    Image(systemName: category.icon)
                        .resizable()
                        .frame(width: 20, height: 20)
                    Text(category.name)
                        .font(.headline)
                }
            }
        }
       
        .navigationBarTitleDisplayMode(.inline)
        .customNavigationBarColor(titleColor: UIColor(settingVModel.selectedAccentColor))
    }
}

// MARK: - UI Sections
extension CategoriesMainView {
    /// View section for spontaneous tasks
    private var spontaneousView: some View {
        Group {
            if !spontaneous.isEmpty {
                HeaderTitleView(title: "Spontaneous", bold: true)
                ForEach(spontaneous, id: \.self) { task in
                    CategoryComplatedCellView(settingVModel: settingVModel, activity: task)
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                if settingVModel.inAppHaptics {
                                    triggerVibration(for: .impactOccurred)
                                }
                                deleteSpontaneous(task)
                            } label: {
                                MainIconView(iconName: AppConstants.IconNames.minus)
                            }
                        }
                }
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }

    /// View section for reminder tasks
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
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            if settingVModel.inAppHaptics {
                                triggerVibration(for: .impactOccurred)
                            }
                            deleteSpontaneous(reminder)
                        } label: {
                            MainIconView(iconName: AppConstants.IconNames.minus)
                        }
                    }
                }
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }

    /// View section for routines
    private var routinesView: some View {
        Group {
            if !routines.isEmpty {
                HeaderTitleView(title: "Routines", bold: true)
                ForEach(routines, id: \.self) { routine in
                    CategoryRoutineView(
                        settingVModel: settingVModel,
                        routine: routine,currentActivity: findActivity(routine),
                        modelController: modelContext,
                        mainVModel: mainVModel
                    )
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            if settingVModel.inAppHaptics {
                                triggerVibration(for: .impactOccurred)
                            }
                            deleteRoutine(routine)
                        } label: {
                            MainIconView(iconName: AppConstants.IconNames.minus)
                        }
                    }
                }
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }

    /// Empty view shown when no activities exist
    private var emptyState: some View {
        Group {
            if reminders.isEmpty && routines.isEmpty && spontaneous.isEmpty {
                ContentUnavailableView("No Activities Found",
                                       systemImage: "calendar.badge.exclamationmark",
                                       description: Text("This category has no active tasks."))
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
}

// MARK: - Data Loading
extension CategoriesMainView {
    /// Loads routines related to this category
    private func getRoutines() {
        routines = category.routins?.filter  { $0.isDeletedString == DeleteRull.notDeleted.rawValue } ?? []
    }
    /// Finds the activity task associated with a routine that matches today's date.
    /// - Parameter routine: The routine to search within.
    /// - Returns: The first ActivityTaskModel with a start date matching today, or `nil` if none found.
    private func findActivity(_ routine: RoutineDataModel) -> ActivityTaskModel? {
        // Safely unwrap the activityTaskModel array and search for one that matches today's date.
        return routine.activityTaskModel?.first { isSameDate(firstDate: $0.startDate) }
    }


    /// Loads reminders related to this category
    private func getReminders() {
        reminders = category.activityTask?.filter { $0.isReminder && $0.isDeletedString == DeleteRull.notDeleted.rawValue } ?? []
    }

    /// Loads spontaneous tasks related to this category
    private func getSpontaneousTasks() {
        spontaneous = category.activityTask?.filter { $0.regular && $0.isDeletedString == DeleteRull.notDeleted.rawValue} ?? []
    }
}

// MARK: - Deletion + Undo
extension CategoriesMainView {
    /// Deletes category reference from a routine and removes it from view if no more link
    private func deleteRoutine(_ routine: RoutineDataModel) {
        ModelCategoryUtils.removeCategory(from: routine, category: category)

        // If routine is no longer linked to this category, remove from UI
        if !(routine.category?.contains(where: { $0.id == category.id }) ?? false) {
            routines.removeAll { $0.id == routine.id }
        }

        // Set redo context and show undo
        redoItem = routine.activityTaskModel?.first
        showRedoTimer()
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }

    /// Deletes category reference from a spontaneous/reminder task
    private func deleteSpontaneous(_ task: ActivityTaskModel) {
        // Remove the selected category from the task
        ModelCategoryUtils.removeCategory(from: task, category: category)

        // ✅ Refresh both lists manually to remove the task if it no longer has this category
        spontaneous = spontaneous.filter { $0.category?.contains(where: { $0.id == category.id }) == true }
        reminders = reminders.filter { $0.category?.contains(where: { $0.id == category.id }) == true }

        // Store the task for undo
        redoItem = task
        showRedoTimer()
        
        // Save changes
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }


    /// Undoes the last deletion by re-adding the category
    private func undoDelete() {
        withAnimation(.spring()) {
            guard let redo = redoItem else { return }

            // Restore category to task
            if redo.category == nil {
                redo.category = [category]
            } else if !(redo.category?.contains(where: { $0.id == category.id }) ?? false) {
                redo.category?.append(category)
            }

            // Restore category to related routine
            if let routine = redo.routine {
                if routine.category == nil {
                    routine.category = [category]
                } else if !(routine.category?.contains(where: { $0.id == category.id }) ?? false) {
                    routine.category?.append(category)
                }

                // Re-insert routine into local list
                if !(routines.contains(where: { $0.id == routine.id })) {
                    routines.append(routine)
                }
            }

            if redo.isReminder && !(reminders.contains(where: { $0.id == redo.id })) {
                reminders.append(redo)
            }

            if redo.regular && !(spontaneous.contains(where: { $0.id == redo.id })) {
                spontaneous.append(redo)
            }


            // Save and cleanup
            attemptSaveContext(context: modelContext) {  generatedAlert in
                alert = generatedAlert
            }
            redoItem = nil
            viewState = .idle
            redoTimer?.invalidate()
        }
    }

    /// Starts the redo (undo) button timer
    private func showRedoTimer() {
        viewState = .showRedoButton
        redoTimer?.invalidate()

        // Hide redo after 5 seconds
        redoTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: false) { _ in
            withAnimation {
                viewState = .idle
                redoItem = nil
            }
        }
    }
}


// ModelCategoryUtils.swift
// Utility struct for removing a specific CategoryModel from associated routines or activities.

struct ModelCategoryUtils {
    
    /// Removes the specified category from the given routine and its associated activity task, if any.
    ///
    /// - Parameters:
    ///   - routine: The `RoutineDataModel` from which the category should be removed.
    ///   - category: The `CategoryModel` to be removed.
    static func removeCategory(from routine: RoutineDataModel, category: CategoryModel) {
        // Remove the category from the routine's category array
        if var routineCategories = routine.category {
            routineCategories.removeAll { $0.id == category.id }
            routine.category = routineCategories
        }

        // If the routine is linked to an activity task (via 1st item in the array), update that task too
        if let activity = routine.activityTaskModel?.first {
            // Remove the category from the activity task's category array
            if var activityCategories = activity.category {
                activityCategories.removeAll { $0.id == category.id }
                activity.category = activityCategories
            }
        }
    }

    /// Removes the specified category from the given activity task.
    ///
    /// - Parameters:
    ///   - task: The `ActivityTaskModel` from which the category should be removed.
    ///   - category: The `CategoryModel` to be removed.
    static func removeCategory(from task: ActivityTaskModel, category: CategoryModel) {
        // Remove the category from the task's category array
        if var taskCategories = task.category {
            taskCategories.removeAll { $0.id == category.id }
            task.category = taskCategories
        }
    }
}
