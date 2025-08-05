//
//  BuildTodayActiviteView.swift
//  EasyStride
//
//  Created by Zlanny on 7/19/25.
//
//
//  BuildTodayActiviteView.swift
//  EasyStride
//
//  Created by Zlanny on 7/19/25.

import SwiftUI
import SwiftData

struct BuildTodayActiviteView<CompletedSection: View, IncompleteSection: View>: View {
    // MARK: - Environment Objects
    @Environment(AddActivityModelView.self) var addVModal: AddActivityModelView
    @Environment(\.presentationMode) var presentationMode
    // MARK: - View Models
    @Bindable var mainVModel: MainViewModel
    @Bindable var settingVModel: SettingViewModel
    @Bindable var historyVModel: HistoryViewModel
    
    // MARK: - Bindings
    @Binding var addActivity: Bool
    @Binding var alert: AppAlert?
    @Binding var notificationsEnabled: Bool
    
    // MARK: - Data
    var currentActivities: [ActivityTaskModel]
    var completedActivities: [ActivityTaskModel]
    var incompleteActivities: [ActivityTaskModel]
    var modelContext: ModelContext
    var colorScheme: ColorScheme
    
    // MARK: - UI Flags
    var showRequiredText: Bool
    var showRoutineRequiredText: Bool
    var showExitButton: Bool
    
    // MARK: - Sections
    let completedActivitiesSection: CompletedSection
    let incompleteActivitiesSection: IncompleteSection
    
    // MARK: - Navigation
    @State private var path: [TaskFlowRoute] = []
    
    // MARK: - Callbacks
    let resetInputItem: () -> Void
    let handleAddOrUpdateActivity: () -> Void
    
    // MARK: - Init
    init(
        mainVModel: Bindable<MainViewModel>,
        settingVModel: Bindable<SettingViewModel>,
        historyVModel: Bindable<HistoryViewModel>,
        addActivity: Binding<Bool>,
        alert: Binding<AppAlert?>,
        notificationsEnabled: Binding<Bool>,
        currentActivities: [ActivityTaskModel],
        completedActivities: [ActivityTaskModel],
        incompleteActivities: [ActivityTaskModel],
        modelContext: ModelContext,
        colorScheme: ColorScheme,
        showRequiredText: Bool,
        showRoutineRequiredText: Bool,
        showExitButton: Bool,
        @ViewBuilder completedActivitiesSection: () -> CompletedSection,
        @ViewBuilder incompleteActivitiesSection: () -> IncompleteSection,
        resetInputItem: @escaping () -> Void,
        handleAddOrUpdateActivity: @escaping () -> Void
    ) {
        self._mainVModel = mainVModel
        self._settingVModel = settingVModel
        self._historyVModel = historyVModel
        self._addActivity = addActivity
        self._alert = alert
        self._notificationsEnabled = notificationsEnabled
        self.currentActivities = currentActivities
        self.completedActivities = completedActivities
        self.incompleteActivities = incompleteActivities
        self.modelContext = modelContext
        self.colorScheme = colorScheme
        self.showRequiredText = showRequiredText
        self.showRoutineRequiredText = showRoutineRequiredText
        self.showExitButton = showExitButton
        self.completedActivitiesSection = completedActivitiesSection()
        self.incompleteActivitiesSection = incompleteActivitiesSection()
        self.resetInputItem = resetInputItem
        self.handleAddOrUpdateActivity = handleAddOrUpdateActivity
    }
    
    // MARK: - View
    var body: some View {
        ZStack(alignment: .bottom) {
            if !incompleteActivities.isEmpty || !currentActivities.isEmpty {
                List {
                    completedActivitiesSection
                    incompleteActivitiesSection
                }
                .listStyle(.grouped)
            } else {
                ContentUnavailableView(
                    AppConstants.AppMessage.noActivity,
                    systemImage: AppConstants.IconNames.taskComplatedTask,
                    description: Text("You don't have any activities yet. Click the add button!")
                )
                .onTapGesture {
                    withAnimation {
                        if settingVModel.inAppHaptics {
                            triggerVibration(for: .impactOccurred)
                        }
                        addActivity.toggle()
                    }
                }
            }
            
            RedoButtonView(settingVModel: settingVModel , colorScheme: colorScheme, viewState: Binding(
                get: { addVModal.viewState },
                set: { addVModal.viewState = $0 }
            ), timer: Binding(
                get: { addVModal.timer },
                set: { addVModal.timer = $0 }
            )) {
                if settingVModel.inAppHaptics {
                    triggerVibration(for: .impactOccurred)
                }
                redoLastAction()
            }
        }
        .reusableAlert($alert)
        .sheet(isPresented: $addActivity, onDismiss: {
            if addVModal.isEditing {
                resetInputItem()
            }
        }) {
            NavigationStack(path: $path) {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack {
                        CreateNewTaskFieldView(addVModal: addVModal, path: $path, settingVModel: settingVModel, showRequiredText: showRequiredText, showRoutineRequiredText: showRoutineRequiredText, modelContext: modelContext, colorScheme: colorScheme, weekStart: historyVModel.weekStart)
                            .navigationDestination(for: TaskFlowRoute.self) { route in
                                switch route {
                                case .selectCategory:
                                    SelectCategoryView(
                                        settingVModel: settingVModel,
                                        addVModal: addVModal,
                                        path: $path,
                                        enableVibration: settingVModel.inAppHaptics,
                                        color: addVModal.color
                                    )
                                case .createNewCategory:
                                    SFCategorySelectionView(addVModal: addVModal, modelContext: modelContext)
                                }
                            }
                        
                        SubmitNewActivityButtonView(
                            color: addVModal.color,
                            isEditing: addVModal.isEditing,
                            enablevibration: settingVModel.inAppHaptics,
                            action: handleAddOrUpdateActivity
                        )
                        .reusableAlert($alert)
                    }
                }
                .padding(.horizontal)
            }
            .accentColor(settingVModel.selectedAccentColor)
            .presentationDetents([.large])
        }
        .onDisappear(perform: resetInputItem)
        .navigationTitle("Today Tasks")
        .navigationBarTitleDisplayMode(.inline)
        .customNavigationBarColor(titleColor: UIColor(settingVModel.selectedAccentColor))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                CreateNewActiviteButtonView(
                    createNewActivity: $addActivity,
                    enablevibration: settingVModel.inAppHaptics,
                    color: settingVModel.selectedAccentColor
                )
                .onAppear {
                    if showExitButton {
                        addActivity = true
                    }
                }
            }
            
            if showExitButton {
                ToolbarItem(placement: .topBarLeading) {
                    SubNavigationCloseButtonView(
                        presentationMode: presentationMode,
                        enableVibration: settingVModel.inAppHaptics,
                        color: settingVModel.selectedAccentColor
                    )
                }
            }
        }
    }
    
    // MARK: - Redo Logic
    private func redoLastAction() {
        withAnimation(.spring()) {
            guard let activity = addVModal.redoActivity else { return }
            
            if activity.taskType == .routine {
                activity.routine?.isDeleted = false
                activity.isDeletedString = DeleteRull.notDeleted.rawValue
            }
            
            activity.isDeleted = false
            activity.isDeletedString = DeleteRull.notDeleted.rawValue
            
            attemptSaveContext(context: modelContext) { generatedAlert in
                alert = generatedAlert
            }
            
            if notificationsEnabled {
                scheduleNotification(for: activity, titlle: activity.taskType ?? .routine)
            }
            addVModal.dismissRedoButton()
        }
    }
}

