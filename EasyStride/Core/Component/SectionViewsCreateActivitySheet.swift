//
//  SectionViewsCreateActivitySheet.swift
//  EasyStride
//
//  Created by Zlanny on 7/29/25.
//

import SwiftUI
import SwiftData

struct SectionViewsCreateActivitySheet: View {
    // MARK: - Bindings
    @Bindable var mainVModel: MainViewModel
    @Bindable var settingVModel: SettingViewModel
    @Bindable var historyVModel: HistoryViewModel
    @Bindable var addVModal = AddActivityModelView()
    @Binding var path: [TaskFlowRoute]
    
    // MARK: - External Dependencies
    var visibleTypes: [TaskType]
    var currentDay: EasyStride?
    var colorScheme: ColorScheme
    var modelContext: ModelContext
    var notificationsEnabled: Bool
    var activities: [ActivityTaskModel]
    var showRequiredText: Bool
    var showRoutineRequiredText: Bool
    var handleAddOrUpdateActivity: () -> Void
    // MARK: - UI State
    @State private var alert: AppAlert?
    
    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                    CreateNewTaskFieldView(addVModal: addVModal, path: $path,visibleTypes: visibleTypes, settingVModel: settingVModel, showRequiredText: showRequiredText, showRoutineRequiredText: showRoutineRequiredText, modelContext: modelContext, colorScheme: colorScheme, weekStart: historyVModel.weekStart)
                    // Submit button: Add or Update
                    SubmitNewActivityButtonView(color: addVModal.color, isEditing: addVModal.isEditing, enablevibration: settingVModel.inAppHaptics, action: handleAddOrUpdateActivity)
                        .reusableAlert($alert)
                        .padding(.bottom)
                    
                }
            .padding(.horizontal)
            .navigationDestination(for: TaskFlowRoute.self) { route in
                switch route {
                case .selectCategory:
                    SelectCategoryView(settingVModel: settingVModel, addVModal: addVModal, path: $path, enableVibration: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor)
                case .createNewCategory:
                    SFCategorySelectionView(addVModal: addVModal, modelContext: modelContext)
                }
            }
        }
        .accentColor(settingVModel.selectedAccentColor)
        .presentationDetents([.large])
    }
}

//#Preview {
//    SectionViewsCreateActivitySheet(mainVModel: <#MainViewModel#>, settingVModel: <#SettingViewModel#>, historyVModel: <#HistoryViewModel#>, colorScheme: <#ColorScheme#>, modelContext: <#ModelContext#>, notificationsEnabled: <#Bool#>, activities: <#[ActivityTaskModel]#>)
//}
