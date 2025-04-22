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

    var category: CategoryModel

    // MARK: - Undo Delete State
    @State private var viewState: TodayTasksViewState = .idle
    @State private var redoItem: ActivityTaskModel?
    @State private var redoTimer: Timer?

    // MARK: - Filtered Lists
    var validReminders: [ReminderDataModel] {
        category.reminders?.filter { !$0.isDeleted } ?? []
    }

    var validRoutines: [RoutineDataModel] {
        category.routins?.filter { !$0.isDeleted } ?? []
    }

    var validRegularTasks: [ActivityTaskModel] {
        category.activityTask?.filter { $0.regular && !$0.isDeleted } ?? []
    }

    // MARK: - Body
    var body: some View {
        ZStack(alignment: .bottom) {
            List {
                reminders
                routine
                spontaneous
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
        .navigationTitle(category.name)
        .customNavigationBarColor(titleColor: UIColor(settingVModel.selectedAccentColor))
    }
}

extension CategoriesMainView {
    private var spontaneous: some View {
        Group {
            if !validRegularTasks.isEmpty {
                HeaderTitleView(title: "Spontaneous",color: getTextColor(for: resolvedColor), bold: true)

                ForEach(validRegularTasks, id: \.self) { task in
                    CategoryComplatedCellView(settingVModel: settingVModel, activity: task)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                triggerVibration(for: .impactOccurred)
                                deleteSpontaneous(task)
                            } label: {
                                SettingSectionIconView(iconName: AppConstants.IconNames.trashCan)
                            }
                        }
                }
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }

    private var reminders: some View {
        Group {
            if !validReminders.isEmpty {
                HeaderTitleView(title: "Reminders",color: getTextColor(for: resolvedColor), bold: true)

                ForEach(validReminders, id: \.self) { reminder in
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
                            SettingSectionIconView(iconName: AppConstants.IconNames.trashCan)
                        }
                    }
                }
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }

    private var routine: some View {
        Group {
            if !validRoutines.isEmpty {
                HeaderTitleView(title: "Routines",color: getTextColor(for: resolvedColor), bold: true)

                ForEach(validRoutines, id: \.self) { routine in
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
                            SettingSectionIconView(iconName: AppConstants.IconNames.trashCan)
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
            if validReminders.isEmpty &&
                validRoutines.isEmpty &&
                validRegularTasks.isEmpty {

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
        reminder.isDeleted = true
        task.isDeleted = true
        redoItem = task
        showRedoTimer()
        saveContext(modelContext: modelContext)
    }

    private func deleteRoutine(_ routine: RoutineDataModel) {
        guard let task = category.activityTask?.first(where: { $0.id == routine.id }) else { return }
        routine.isDeleted = true
        task.isDeleted = true
        redoItem = task
        showRedoTimer()
        saveContext(modelContext: modelContext)
    }

    private func deleteSpontaneous(_ task: ActivityTaskModel) {
        task.isDeleted = true
        redoItem = task
        showRedoTimer()
        saveContext(modelContext: modelContext)
    }

    private func undoDelete() {
        withAnimation(.spring()) {
            if let redo = redoItem {
                redo.isDeleted = false
                redo.routine?.isDeleted = false
                redo.reminder?.isDeleted = false
                saveContext(modelContext: modelContext)
                redoItem = nil
                viewState = .idle
                redoTimer?.invalidate()
            }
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
