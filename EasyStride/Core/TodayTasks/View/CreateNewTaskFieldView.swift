//
//  CreateNewTaskFieldView.swift
//  EasyStride
//
//  Created by Zlanny on 1/13/25.
//


import SwiftUI
import SwiftData

struct CreateNewTaskFieldView: View {
    // MARK: - Bindings
    @Bindable var addVModal: AddActivityModelView
    @Binding var path: [TaskFlowRoute]
    @Environment(\.presentationMode) var presentationMode
    
    // MARK: - State
    var visibleTypes: [TaskType] = TaskType.allCases
    var settingVModel: SettingViewModel
    var showRequiredText: Bool
    var showRoutineRequiredText: Bool
    var modelContext: ModelContext
    var colorScheme: ColorScheme
    // MARK: - Body
    var body: some View {

        ScrollView(.vertical, showsIndicators: false) {
            
            VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
                
                // MARK: - Title Input Field
                textField
                
                // MARK: - Days of Week (For Routine)
                routineField
                
                // MARK: - Time Picker
                timePickerField
                
                // MARK: - Date Pickers
                datePickerField
                // MARK: - Routine End date Pickers
                endDatePickerField
                
                if addVModal.taskType == .reminder || addVModal.taskType == .routine {
                    Divider()
                }
                
                // MARK: - Task Type Picker
                TaskPickers
                
                Divider()
                
                // MARK: - Category Selector
                categoryField
                
                Divider()
				// MARK: - Counter Selector
				coutnerField

				Divider()
                // MARK: - Color Picker
                colorField
                
                Divider()
                
                // MARK: - Notes Field
                noteField
            }
            .padding(.top, AppConstants.Spacing.medium)
            .padding(.horizontal)
        }
        .navigationTitle(addVModal.taskType.rawValue.capitalized)
        .navigationBarTitleDisplayMode(.inline)
        .customNavigationBarColor(titleColor: UIColor(settingVModel.selectedAccentColor))
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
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
                HStack(spacing: AppConstants.Spacing.small) {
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
                DefaultTextView(title: "Tap to select categories", color: .gray.opacity(0.4))
            }
        }
        .padding(AppConstants.Spacing.small)
        .background(Color.black.opacity(0.1))
        .cornerRadius(AppConstants.Sizes.cornerRadius)
    }
}

extension CreateNewTaskFieldView {
    private var textField : some View {
        VStack(alignment: .leading, spacing: 0) {
            if showRequiredText {
                DefaultTextView(title: AppConstants.AlertUtility.fieldRequired, color: .red)
            }
            SelectActivityView(
                title: $addVModal.activityString, vModel: addVModal,
                color: showRequiredText ? .red : addVModal.color
            )
        }
    }
	private var coutnerField : some View {
		HStack(spacing: AppConstants.Spacing.medium)  {
			DefaultTextView(title: "Counter", color: addVModal.color)
			SelectStepperNumber(
				title: $addVModal.counterName,
				vModel: addVModal,
				color: addVModal.color
			)
			Menu {
				ForEach(0...50, id: \.self) { number in
					Button("\(number)") {
						addVModal.counter = number
					}
				}
			} label: {
				let counterString = String(addVModal.counter ?? 0)
				MainIconView(iconName: "\(counterString).circle.fill", color: getTextColor(for: addVModal.color))
					.padding(AppConstants.Padding.small)
					.background(
						Group {
							if #available(iOS 26.0, *) {
								Color.clear
							} else {
								Color(.clear)
									.background(addVModal.color)
									.clipShape(Circle())
							}
						}
					)
					.modifier(GlassEffectIfAvailableModifier(color: addVModal.color))
			}
		}
	}


    @ViewBuilder
    private var routineField : some View {
        if addVModal.taskType == .routine {
            if showRoutineRequiredText {
                DefaultTextView(title: AppConstants.AlertUtility.fieldRequired, color: .red)
            }
            VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
                SelectDaysOfTheWeekView(
                    selectedDays: $addVModal.selectedDays, weekStart: settingVModel.weekStart,
                    color: addVModal.color,
                    colorTheBox:settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black, enableVibration: settingVModel.inAppHaptics
                )
                
                
                
                Divider()
            }
        }
    }
    @ViewBuilder
    private var timePickerField : some View {
            SelectTimeView(startDate: $addVModal.selectedTime, color: addVModal.color)
    }
    
    @ViewBuilder
    private var datePickerField : some View {
        if addVModal.taskType == .reminder {
            Divider()
            SelectDateView(selectedDate: $addVModal.selectedDate, color: addVModal.color)
        }
    }
    @ViewBuilder
    private var endDatePickerField : some View {
        if addVModal.taskType == .routine {
            Divider()
            SelectDateView(startDate: "Ends", selectedDate: $addVModal.endDate, color: addVModal.color)
        }
    }
    private var TaskPickers : some View {
        HStack(spacing: AppConstants.Spacing.medium) {
            DefaultTextView(title: "Task Type", color: addVModal.color)
            TaskTypePickerView(selectedTaskType: $addVModal.taskType, visibleTypes: visibleTypes)
        }
    }
    private var categoryField : some View {
        HStack(spacing: AppConstants.Spacing.medium) {
            // Navigate to SelectCategoryView
            Button {
                path.append(.selectCategory)
            } label: {
                HStack {
                    DefaultTextView(title: "Category", color: addVModal.color)
					CategoryShowingView(addVModal: addVModal, eenableVibration: settingVModel.inAppHaptics)
                }

            }
            
            // Navigate to CreateNewCategoryView
            Button {
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                path.append(.createNewCategory)
            } label: {
                MainIconView(iconName: AppConstants.IconNames.pluscircle, color: getTextColor(for: addVModal.color))
                    .padding(AppConstants.Padding.small)
                    .background(
                        Group {
                            if #available(iOS 26.0, *) {
                                Color.clear
                            } else {
                                Color(.clear)
									.background(addVModal.color)
                                    .clipShape(Circle())
                            }
                        }
                    )
                    .modifier(GlassEffectIfAvailableModifier(color: addVModal.color))
            }


        }
    }
    private var colorField : some View {
        HStack(spacing: AppConstants.Spacing.medium) {
            ColorPicker(selection: $addVModal.color) {
                DefaultTextView(title: "Background", color: addVModal.color)
            }
            
            SelectColorView(color: $addVModal.color, enableVibrationFeedback: settingVModel.inAppHaptics)
        }
    }
    private var noteField : some View {
        ZStack(alignment: .topTrailing) {
            AddTaskNoteView(vModel: addVModal, color: addVModal.color, notes: $addVModal.notes)
                .safeAreaPadding(.bottom)
            if !addVModal.notes.isEmpty {
                MainIconView(iconName:AppConstants.IconNames.eraser, color: addVModal.color)
                    .padding(AppConstants.Spacing.small)
                    .onTapGesture { addVModal.notes = "" }
            }
        }
    }
}

fileprivate struct ConditionalCircleBackground: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .glassEffect()
        } else {
            content
                .background(.ultraThinMaterial)
                .clipShape(Circle())
        }
    }
}

//#Preview {
//    CreateNewTaskFieldView(addVModal: AddActivityModelView(), showRequiredText: true, showRoutineRequiredText: false, modelContext: ModelContext )
//}

