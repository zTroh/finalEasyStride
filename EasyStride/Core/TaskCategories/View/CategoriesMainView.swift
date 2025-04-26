//
//  CategoriesMainView.swift
//  EasyStride
//
//  Created by Zlanny on 4/21/25.
//

import SwiftUI
import SwiftData

struct CategoriesMainView: View {
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(\.modelContext) private var modelContext: ModelContext
    @Query private var reminders: [ReminderDataModel]
    @Query private var routines: [RoutineDataModel]
    @Query private var spontaneous: [ActivityTaskModel]
    var category: CategoryModel

    // MARK: - Undo Delete State
    @State private var viewState: TodayTasksViewState = .idle
    @State private var redoItem: ActivityTaskModel?
    @State private var redoTimer: Timer?

    
    
    init( category: CategoryModel) {
        self.category = category
        self._reminders = Query(filter: ReminderDataModel.allCategory(for: category.id))
        self._routines = Query(filter: RoutineDataModel.allCategory(for: category.id))
        self._spontaneous = Query(filter: ActivityTaskModel.allCategory(for: category.id))
    }
    
    // MARK: - Body
    var body: some View {
        ZStack(alignment: .bottom) {
            List {
                remindersView
                routinesView
                spontaneousView
                emptyState
            }
            .listStyle(.grouped)
            .background(resolvedColor)
            .scrollContentBackground(.hidden)
            RedoButtonView(viewState: $viewState, timer: $redoTimer) {
                triggerVibration(for: .impactOccurred)
                undoDelete()
            }
        }
        .toolbar {
                ToolbarItem(placement: .principal) { // 👈 Replaces the center title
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

extension CategoriesMainView {
    private var spontaneousView: some View {
        Group {
            if !spontaneous.isEmpty {
                HeaderTitleView(title: "Spontaneous",color: getTextColor(for: resolvedColor), bold: true)

                ForEach(spontaneous, id: \.self) { task in
                    CategoryComplatedCellView(settingVModel: settingVModel, activity: task)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                triggerVibration(for: .impactOccurred)
                                deleteSpontaneous(task)
                            } label: {
                                SettingSectionIconView(iconName: AppConstants.IconNames.minus)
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
                HeaderTitleView(title: "Reminders",color: getTextColor(for: resolvedColor), bold: true)

                ForEach(reminders, id: \.self) { reminder in
                    CategoryReminderView(
                        settingVModel: settingVModel,
                        reminder: reminder,
                        modelController: modelContext,
                        mainVModel: mainVModel
                    )
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            triggerVibration(for: .impactOccurred)
                            deleteReminder(reminder)
                        } label: {
                            SettingSectionIconView(iconName: AppConstants.IconNames.minus)
                            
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
                HeaderTitleView(title: "Routines",color: getTextColor(for: resolvedColor), bold: true)

                ForEach(routines, id: \.self) { routine in
                    CategoryRoutineView(
                        settingVModel: settingVModel,
                        routine: routine,
                        modelController: modelContext,
                        mainVModel: mainVModel
                    )
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            triggerVibration(for: .impactOccurred)
                            deleteRoutine(routine)
                        } label: {
                            SettingSectionIconView(iconName: AppConstants.IconNames.minus)
                        }
                    }
                }
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }

    private var emptyState: some View {
        Group {
            if reminders.isEmpty &&
                routines.isEmpty &&
                spontaneous.isEmpty {

                ContentUnavailableView("No Activities Found",
                                       systemImage: "calendar.badge.exclamationmark",
                                       description: Text("This category has no active tasks."))
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
}

extension CategoriesMainView {
    private var resolvedColor: Color {
        Color(hex: category.colorHex) ?? .gray
    }
    private func deleteReminder(_ reminder: ReminderDataModel) {
        guard let task = category.activityTask?.first(where: { $0.id == reminder.id }) else { return }

        // Remove the current category from the reminder's category array
        if var reminderCategories = reminder.category {
            reminderCategories.removeAll { $0.id == category.id }
            reminder.category = reminderCategories
        }

        // Remove the current category from the task's category array
        if var taskCategories = task.category {
            taskCategories.removeAll { $0.id == category.id }
            task.category = taskCategories
        }

        // Store for undo
        redoItem = task
        showRedoTimer()
        saveContext(modelContext: modelContext)
    }


    private func deleteRoutine(_ routine: RoutineDataModel) {
        guard let task = category.activityTask?.first(where: { $0.id == routine.id }) else { return }

        // Remove the current category from the task's category array
        if var taskCategories = task.category {
            taskCategories.removeAll { $0.id == category.id }
            task.category = taskCategories
        }

        // Remove the current category from the routine's category array (if needed)
        if var routineCategories = routine.category {
            routineCategories.removeAll { $0.id == category.id }
            routine.category = routineCategories
        }

        redoItem = task
        showRedoTimer()
        saveContext(modelContext: modelContext)
    }


    private func deleteSpontaneous(_ task: ActivityTaskModel) {
        // Remove the current category from the task's category list
        if var taskCategories = task.category {
            taskCategories.removeAll { $0.id == category.id }
            task.category = taskCategories
        }

        // Store the task for undo
        redoItem = task
        showRedoTimer()
        saveContext(modelContext: modelContext)
    }


    private func undoDelete() {
        withAnimation(.spring()) {
            guard let redo = redoItem else { return }

            // Restore the category to the routine if needed
            if let routine = redo.routine {
                if routine.category == nil {
                    routine.category = [category]
                } else if !(routine.category?.contains(where: { $0.id == category.id }) ?? false) {
                    routine.category?.append(category)
                }
            }

            // Restore the category to the reminder if needed
            if let reminder = redo.reminder {
                if reminder.category == nil {
                    reminder.category = [category]
                } else if !(reminder.category?.contains(where: { $0.id == category.id }) ?? false) {
                    reminder.category?.append(category)
                }
            }

            // Restore the category to the main ActivityTaskModel
            if redo.category == nil {
                redo.category = [category]
            } else if !(redo.category?.contains(where: { $0.id == category.id }) ?? false) {
                redo.category?.append(category)
            }

            // Save and reset state
            saveContext(modelContext: modelContext)
            redoItem = nil
            viewState = .idle
            redoTimer?.invalidate()
        }
    }


    private func showRedoTimer() {
        viewState = .showRedoButton
        redoTimer?.invalidate()
        redoTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: false) { _ in
            withAnimation {
                viewState = .idle
                redoItem = nil
            }
        }
    }
}



//#Preview {
//    CategoriesMainView()
//}
