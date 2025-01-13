//
//  CreateNewTaskFieldView.swift
//  EasyStride
//
//  Created by Zlanny on 1/13/25.
//

import SwiftUI

struct CreateNewTaskFieldView: View {
    @Bindable var addVModal:AddActivityModelView
    var showRequiredText: Bool
    var body: some View {
                VStack(spacing: AppConstants.Spacing.small) {
                    VStack(alignment: .leading) {
                        SelectActivityView(vModel: addVModal, color: addVModal.color, title: $addVModal.activityString)
                            .padding(.top, AppConstants.Spacing.medium)
                            .padding(.leading, showRequiredText ? AppConstants.Spacing.small : 0)
                            .background(RoundedRectangle(cornerRadius: 10).stroke(showRequiredText ? Color.red : Color.clear, lineWidth: 2))
                        if showRequiredText {
                            MidStringView(title: AppConstants.AlertUtility.fieldRequired, color: .red)
                        }
                    }
                    
                    if addVModal.taskType == .routine {
                        SelectDaysOfTheWeekView(selectedDays: $addVModal.selectedDays, color: addVModal.color)
                        Divider()
                    }
                    
                    SelectTimeView(startDate: $addVModal.selectedTime, color: addVModal.color)
                    
                    if addVModal.taskType == .reminder {
                        Divider()
                        SelectDateView(selectedDate: $addVModal.selectedDate, color: addVModal.color)
                        Divider()
                        RepeatSelectionView(selectedRepeatOption: $addVModal.selectedRepeatOption, repeatOptions: addVModal.repeatOptions,color: addVModal.color)
                    }
                    
                    Divider()
                    
                    HStack(spacing: AppConstants.Spacing.medium) {
                        HStack {
                            SettingSectionIconView(iconName: AppConstants.IconNames.taskComplatedTask, color: addVModal.color)
                            MidStringView(title: "Task Type", color: addVModal.color)
                        }
                        TaskTypePickerView(selectedTaskType: $addVModal.taskType)
                    }
                    Divider()
                    HStack{
                        
                        NavigationLink(destination: SelectCategoryView(selectedSymbols: $addVModal.selectedSymbols)) {
                            HStack(spacing: AppConstants.Spacing.medium)  {
                                SettingSectionIconView(iconName: AppConstants.IconNames.tray, color: addVModal.color)
                                MidStringView(title: "Category", color: addVModal.color)
                                
                                CategoryShowingView(addVModal: addVModal)
                            }
                        }
                        NavigationLink {
                            SFCategorySelectionView(name: $addVModal.categoryName, image: $addVModal.categoryImage, categoryColor: $addVModal.categoryColor)
                        } label: {
                            SettingSectionIconView(iconName: AppConstants.IconNames.pluscircle, color: addVModal.color)
                        }
                        
                    }
                    Divider()
                    HStack(spacing: AppConstants.Spacing.medium) {
                        ColorPicker(selection: $addVModal.color) {
                            HStack {
                                SettingSectionIconView(iconName: AppConstants.IconNames.paintbrush, color: addVModal.color)
                                MidStringView(title: "Color", color: addVModal.color)
                            }
                        }
                        SelectColorView(color: $addVModal.color)
                    }
                    Divider()
                    AddTaskNoteView(color: addVModal.color, notes: $addVModal.notes)
                    Divider()
                    .safeAreaPadding(.bottom)
                }
        
    }
}

fileprivate struct CategoryShowingView: View {
    var addVModal: AddActivityModelView
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            if !addVModal.selectedSymbols.isEmpty {
                HStack(spacing: 12) {
                    ForEach(addVModal.selectedSymbols.sorted(), id: \.self) { symbol in
                        SelectedCategoryView(symbol: symbol, categoryName: symbol) {
                            addVModal.selectedSymbols.remove(symbol)
                        }
                        .id(symbol) // Assign unique IDs for scrolling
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

#Preview {
    CreateNewTaskFieldView(addVModal: AddActivityModelView(), showRequiredText: true)
}
