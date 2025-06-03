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

    @Query private var reminders: [ActivityTaskModel]
    @Query private var spontaneous: [ActivityTaskModel]

    @Bindable var category: CategoryModel

    @State private var viewState: TodayTasksViewState = .idle
    @State private var redoItem: ActivityTaskModel?
    @State private var redoTimer: Timer?
    @State private var routines: [RoutineDataModel] = []

    init(category: CategoryModel) {
        self.category = category
        self._reminders = Query(filter: ActivityTaskModel.allCategoryForReminders(for: category.id))
        self._spontaneous = Query(filter: ActivityTaskModel.allCategory(for: category.id))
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
            fetchNewRoutines()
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
                HeaderTitleView(title: "Reminders", bold: true)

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
    private func fetchNewRoutines() {
        routines = category.routins ?? []
    }

    private func deleteRoutine(_ routine: RoutineDataModel) {
        ModelCategoryUtils.removeCategory(from: routine, category: category)

        // ✅ Remove from the catRoutines array if the routine no longer has this category
        if !(routine.category?.contains(where: { $0.id == category.id }) ?? false) {
            routines.removeAll { $0.id == routine.id }
        }

        // Save redo info and context
        redoItem = routine.activityTaskModel?.first
        showRedoTimer()
        saveContext(modelContext: modelContext)
    }


    private func deleteSpontaneous(_ task: ActivityTaskModel) {
        ModelCategoryUtils.removeCategory(from: task, category: category)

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

                // 🔄 Add back to catRoutines if it was removed
                if !(routines.contains(where: { $0.id == routine.id })) {
                    routines.append(routine)
                }
            }

            // 💾 Save and reset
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
