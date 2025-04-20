//
//  CreateNewTaskFieldView.swift
//  EasyStride
//
//  Created by Zlanny on 1/13/25.
//


import SwiftUI
import SwiftData

struct CreateNewTaskFieldView: View {
    @Bindable var addVModal: AddActivityModelView
    @Binding var path: [TaskFlowRoute]
    var settingVModel: SettingViewModel
    var showRequiredText: Bool
    var showRoutineRequiredText: Bool
    var modelContext: ModelContext
    @Environment(\.presentationMode) var presentationMode
    var body: some View {
        VStack(spacing: AppConstants.Spacing.small) {
            VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
                SelectActivityView(vModel: addVModal, color: addVModal.color, title: $addVModal.activityString)
                    .padding(.top, AppConstants.Spacing.medium)
                    .padding(.leading, showRequiredText ? AppConstants.Spacing.small : 0)
                    .background(RoundedRectangle(cornerRadius: 10).stroke(showRequiredText ? Color.red : Color.clear, lineWidth: 2))
                if showRequiredText {
                    MidStringView(title: AppConstants.AlertUtility.fieldRequired, color: .red)
                   Divider()
                }
            }
            
            if addVModal.taskType == .routine {
                VStack(alignment: .leading,spacing: AppConstants.Spacing.small) {
                    SelectDaysOfTheWeekView(selectedDays: $addVModal.selectedDays, color: addVModal.color, colorTheBox: settingVModel.backgroundColor() == .dark ? Color.white : Color.black)
                    if showRoutineRequiredText {
                        MidStringView(title: AppConstants.AlertUtility.fieldRequired, color: .red)
                    }
                    if addVModal.taskType == .reminder || addVModal.taskType == .routine {
                        Divider()
                    }
                }
            }
            
            if addVModal.taskType == .reminder || addVModal.taskType == .routine {
                SelectTimeView(startDate: $addVModal.selectedTime, color: addVModal.color)
            }
            
            if addVModal.taskType == .reminder {
                Divider()
                SelectDateView(selectedDate: $addVModal.selectedDate, color: addVModal.color)
                //                Divider()
                //                RepeatSelectionView(selectedRepeatOption: $addVModal.selectedRepeatOption,color: addVModal.color)
            }
            if addVModal.taskType == .routine {
                Divider()
                SelectDateView(startDate: "Ends", selectedDate: $addVModal.endDate, color: addVModal.color)
                //                Divider()
                //                RepeatSelectionView(selectedRepeatOption: $addVModal.selectedRepeatOption,color: addVModal.color)
            }
            if addVModal.taskType == .reminder || addVModal.taskType == .routine {
                Divider()
            }
            
            HStack(spacing: AppConstants.Spacing.medium) {
                HStack {
                    MidStringView(title: "Task Type", color: addVModal.color)
                }
                TaskTypePickerView(selectedTaskType: $addVModal.taskType)
            }
            Divider()
            // 🔁 Replaced NavigationLinks with buttons that push to path
            HStack(spacing: AppConstants.Spacing.medium) {
                Button {
                    path.append(TaskFlowRoute.selectCategory)
                } label: {
                    HStack {
                        MidStringView(title: "Category", color: addVModal.color)
                    }
                    CategoryShowingView(addVModal: addVModal)
                }
                
                Button {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    path.append(TaskFlowRoute.createNewCategory)
                } label: {
                    SettingSectionIconView(iconName: AppConstants.IconNames.pluscircle, color: addVModal.color)
                }
            }
            Divider()
            HStack(spacing: AppConstants.Spacing.medium) {
                ColorPicker(selection: $addVModal.color) {
                    MidStringView(title: "Background", color: addVModal.color)
                }
                SelectColorView(color: $addVModal.color)
            }
            Divider()
            AddTaskNoteView(vModel: addVModal, color: addVModal.color, notes: $addVModal.notes)
                .safeAreaPadding(.bottom)
        }
        .customNavigationBarColor(titleColor: UIColor(settingVModel.selectedAccentColor))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                SubNavigationCloseButtonView(presentationMode: presentationMode, color: addVModal.color)
            }
        }
    }
}

fileprivate struct CategoryShowingView: View {
    var addVModal: AddActivityModelView
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            if !addVModal.allSeletedCategories.isEmpty {
                HStack(spacing: 12) {
                    ForEach(addVModal.allSeletedCategories, id: \.self) { category in
                        SelectedCategoryView(category: category) {
                            triggerVibration(for: .impactOccurred)
                            addVModal.allSeletedCategories.removeAll { $0.id == category.id }
                        }
                        .id(category.id) // Assign unique IDs for scrolling
                    }
                }
                
            } else {
                MidStringView(title: "Tap to select categories",color: .gray.opacity(0.4))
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
