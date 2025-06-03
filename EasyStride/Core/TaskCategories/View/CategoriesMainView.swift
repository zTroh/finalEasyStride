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

    @State private var reminders: [ActivityTaskModel] = []
    @State private var spontaneous: [ActivityTaskModel] = []
    @State private var routines: [RoutineDataModel] = []

    @State private var viewState: TodayTasksViewState = .idle
    @State private var redoItem: ActivityTaskModel?
    @State private var redoTimer: Timer?

    @Bindable var category: CategoryModel

    init(category: CategoryModel) {
        self.category = category
    }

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

            RedoButtonView(viewState: $viewState, timer: $redoTimer) {
                triggerVibration(for: .impactOccurred)
                undoDelete()
            }
        }
        .onAppear {
            getRoutines()
            getSpontaneousTasks()
            getReminders()
        }
        .toolbar {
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

extension CategoriesMainView {
    private var spontaneousView: some View {
        Group {
            if !spontaneous.isEmpty {
                HeaderTitleView(title: "Spontaneous", bold: true)
                ForEach(spontaneous, id: \.self) { task in
                    CategoryComplatedCellView(settingVModel: settingVModel, activity: task)
                        .swipeActions(edge: .trailing) {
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
                            triggerVibration(for: .impactOccurred)
                            deleteSpontaneous(reminder)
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
                HeaderTitleView(title: "Routines", bold: true)
                ForEach(routines, id: \.self) { routine in
                    CategoryRoutineView(
                        settingVModel: settingVModel,
                        routine: routine,
                        modelController: modelContext,
                        mainVModel: mainVModel
                    )
                    .swipeActions(edge: .trailing) {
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


extension CategoriesMainView {
    private func getRoutines() {
        routines = category.routins ?? []
    }

    private func getReminders() {
        reminders = category.activityTask?.filter { $0.isReminder } ?? []
    }

    private func getSpontaneousTasks() {
        spontaneous = category.activityTask?.filter { $0.regular } ?? []
    }

    private func deleteRoutine(_ routine: RoutineDataModel) {
        ModelCategoryUtils.removeCategory(from: routine, category: category)

        if !(routine.category?.contains(where: { $0.id == category.id }) ?? false) {
            routines.removeAll { $0.id == routine.id }
        }

        redoItem = routine.activityTaskModel?.first
        showRedoTimer()
        saveContext(modelContext: modelContext)
    }

    private func deleteSpontaneous(_ task: ActivityTaskModel) {
        ModelCategoryUtils.removeCategory(from: task, category: category)

        if task.category?.isEmpty ?? true {
            spontaneous.removeAll { $0.id == task.id }
            reminders.removeAll { $0.id == task.id }
        }

        redoItem = task
        showRedoTimer()
        saveContext(modelContext: modelContext)
    }

    private func undoDelete() {
        withAnimation(.spring()) {
            guard let redo = redoItem else { return }

            // ✅ Restore category to the activity
            if redo.category == nil {
                redo.category = [category]
            } else if !(redo.category?.contains(where: { $0.id == category.id }) ?? false) {
                redo.category?.append(category)
            }

            // ✅ Restore category to its associated routine
            if let routine = redo.routine {
                if routine.category == nil {
                    routine.category = [category]
                } else if !(routine.category?.contains(where: { $0.id == category.id }) ?? false) {
                    routine.category?.append(category)
                }

                // 🔄 Add back to routines if missing
                if !(routines.contains(where: { $0.id == routine.id })) {
                    routines.append(routine)
                }
            }

            // 🔄 Handle restored reminders or spontaneous
            if redo.isReminder && !(reminders.contains(where: { $0.id == redo.id })) {
                reminders.append(redo)
            }

            if redo.regular && !(spontaneous.contains(where: { $0.id == redo.id })) {
                spontaneous.append(redo)
            }

            // 💾 Save & clean up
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

// ModelCategoryUtils.swift
struct ModelCategoryUtils {
    static func removeCategory(from routine: RoutineDataModel, category: CategoryModel) {
        if var routineCategories = routine.category {
            routineCategories.removeAll { $0.id == category.id }
            routine.category = routineCategories
        }

        if let activity = routine.activityTaskModel?.first {
            if var activityCategories = activity.category {
                activityCategories.removeAll { $0.id == category.id }
                activity.category = activityCategories
            }
        }
    }

    static func removeCategory(from task: ActivityTaskModel, category: CategoryModel) {
        if var taskCategories = task.category {
            taskCategories.removeAll { $0.id == category.id }
            task.category = taskCategories
        }
    }
}
