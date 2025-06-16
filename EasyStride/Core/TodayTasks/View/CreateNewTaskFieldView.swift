//
//  CreateNewTaskFieldView.swift
//  EasyStride
//
//  Created by Zlanny on 1/13/25.
//


import SwiftUI
import SwiftData

struct CreateNewTaskFieldView: View {
    // MARK: - Dependencies
    @Bindable var addVModal: AddActivityModelView
    @Binding var path: [TaskFlowRoute]
    
    var visibleTypes: [TaskType] = TaskType.allCases
    var settingVModel: SettingViewModel
    var showRequiredText: Bool
    var showRoutineRequiredText: Bool
    var modelContext: ModelContext
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.colorScheme) private var colorScheme
    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
            
            // MARK: - Title Input Field
            VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
                SelectActivityView(
                    vModel: addVModal,
                    color: addVModal.color,
                    title: $addVModal.activityString
                )
                .padding(.top, AppConstants.Spacing.medium)
                .padding(.leading, showRequiredText ? AppConstants.Spacing.small : 0)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(showRequiredText ? Color.red : Color.clear, lineWidth: 2)
                )

                if showRequiredText {
                    MidStringView(title: AppConstants.AlertUtility.fieldRequired, color: .red)
                    Divider()
                }
            }

            // MARK: - Days of Week (For Routine)
            if addVModal.taskType == .routine {
                VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
                    SelectDaysOfTheWeekView(
                        selectedDays: $addVModal.selectedDays,
                        color: addVModal.color,
                        colorTheBox:settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black, enableVibration: settingVModel.inAppHaptics
                    )

                    if showRoutineRequiredText {
                        MidStringView(title: AppConstants.AlertUtility.fieldRequired, color: .red)
                    }

                    Divider()
                }
            }

            // MARK: - Time Picker
            if addVModal.taskType == .reminder || addVModal.taskType == .routine {
                SelectTimeView(startDate: $addVModal.selectedTime, color: addVModal.color)
            }

            // MARK: - Date Pickers
            if addVModal.taskType == .reminder {
                Divider()
                SelectDateView(selectedDate: $addVModal.selectedDate, color: addVModal.color)
            }

            if addVModal.taskType == .routine {
                Divider()
                SelectDateView(startDate: "Ends", selectedDate: $addVModal.endDate, color: addVModal.color)
            }

            if addVModal.taskType == .reminder || addVModal.taskType == .routine {
                Divider()
            }

            // MARK: - Task Type Picker
            HStack(spacing: AppConstants.Spacing.medium) {
                MidStringView(title: "Task Type", color: addVModal.color)
                TaskTypePickerView(selectedTaskType: $addVModal.taskType, visibleTypes: visibleTypes)
            }

            Divider()

            // MARK: - Category Selector
            HStack(spacing: AppConstants.Spacing.medium) {
                // Navigate to SelectCategoryView
                Button {
                    path.append(.selectCategory)
                } label: {
                    HStack {
                        MidStringView(title: "Category", color: addVModal.color)
                    }
                    CategoryShowingView(addVModal: addVModal, eenableVibration: settingVModel.inAppHaptics)
                }

                // Navigate to CreateNewCategoryView
                Button {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    path.append(.createNewCategory)
                } label: {
                    MainIconView(iconName: AppConstants.IconNames.pluscircle, color: addVModal.color)
                }
                .padding(AppConstants.Padding.small)
                .background(.ultraThinMaterial )
                .clipShape(Circle())
            }

            Divider()

            // MARK: - Color Picker
            HStack(spacing: AppConstants.Spacing.medium) {
                ColorPicker(selection: $addVModal.color) {
                    MidStringView(title: "Background", color: addVModal.color)
                }
                SelectColorView(color: $addVModal.color, enableVibrationFeedback: settingVModel.inAppHaptics)
            }

            Divider()

            // MARK: - Notes Field
            HStack(spacing: AppConstants.Spacing.medium) {
                MidStringView(title: "Note", color: addVModal.color)
                AddTaskNoteView(vModel: addVModal, color: addVModal.color, notes: $addVModal.notes)
                    .safeAreaPadding(.bottom)
                if !addVModal.notes.isEmpty {
                    MainIconView(iconName:AppConstants.IconNames.eraser, color: addVModal.color)
                        .onTapGesture { addVModal.notes = "" }
                }
            }
        }
        .navigationTitle(addVModal.taskType.rawValue.capitalized)
        .navigationBarTitleDisplayMode(.inline)
        .customNavigationBarColor(titleColor: UIColor(settingVModel.selectedAccentColor))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                SubNavigationCloseButtonView(presentationMode: presentationMode,enableVibration: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor)
            }
        }
    }
}


fileprivate struct CategoryShowingView: View {
    var addVModal: AddActivityModelView
    var eenableVibration: Bool
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            if !addVModal.allSeletedCategories.isEmpty {
                HStack(spacing: 12) {
                    ForEach(addVModal.allSeletedCategories, id: \.self) { category in
                        SelectedCategoryView(category: category) {
                            if eenableVibration {
                                triggerVibration(for: .impactOccurred)
                            }
                            addVModal.allSeletedCategories.removeAll { $0.id == category.id }
                        }
                        .id(category.id)
                    }
                }
            } else {
                MidStringView(title: "Tap to select categories", color: .gray.opacity(0.4))
            }
        }
        .padding(AppConstants.Spacing.small)
        .background(Color.black.opacity(0.1))
        .cornerRadius(AppConstants.Sizes.cornerRadius)
    }
}


//#Preview {
//    CreateNewTaskFieldView(addVModal: AddActivityModelView(), showRequiredText: true, showRoutineRequiredText: false, modelContext: ModelContext )
//}
