//
//  TodayRoutineCellView.swift
//  EasyStride
//
//  Created by Zlanny on 1/29/25.
//

import SwiftUI
import SwiftData

struct TodayRoutineCellView: View {
    @State var settingVModel: SettingViewModel
    let activity: ActivityTaskModel
    let activities: [ActivityTaskModel]
    let currentDay: EasyStride?
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(\.modelContext) private  var modelContext: ModelContext
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    @Environment(\.presentationMode) var presentationMode
    @State private var isExpanded: Bool = true
    @State private var checkBoxSize: CGSize = .zero
    @State private var alert: AppAlert?

	// MARK: - Dependencies
	@AppStorage(AppConstants.UserDefault.AppStorage.notificationsEnabled) var notificationsEnabled: Bool = true

    let date: Date?
    var body: some View {
        VStack(alignment: .leading){
            VStack {
                HStack(alignment: .top, spacing: AppConstants.Spacing.small) {
                    StatusIndicatorView(
                        color:indicatorColor(activityType: .routine)
                    )
                    RoutineDetailsView(title: activity.activityText, note: activity.notes, status: activity.isComplete, selectedDays: activity.daysOfWeek ?? "", time: activity.routine?.time, endDate: activity.endDate, lineLimit: true, color:  getTextColor(for: resolvedColor(for: activity.colorHex)))
                    conditionalCheckBox(for: activity, on: date)
                        .frame(maxHeight: .infinity)
                }
				if let counter = activity.counter, counter > 0 {
					HStack {
						let valueBinding = Binding<Int>(
							get: { activity.counterAmount ?? 0 },
							set: { newValue in
								// Clamp to allowed range 0...counter
								let clamped = min(max(newValue, 0), counter)
								activity.counterAmount = clamped
								attemptSaveContext(context: modelContext) { alert = $0 }
							}
						)
						HStack() {
							let amount = activity.counterAmount ?? 0
							ForEach(0..<counter, id: \.self) { index in
								let isActive = index < amount
								MainIconView(
									iconName: isActive ? AppConstants.IconNames.check : AppConstants.IconNames.xmark,
									color: isActive ? Color(AppConstants.Colors.checkStatusColor) : Color.gray
								)
								.animation(.easeInOut(duration: 0.2), value: amount)
							}
						}
							Stepper("", value: valueBinding, in: 0...counter)
								.onChange(of: valueBinding.wrappedValue) { oldValue, newValue in
									// Respond to counter changes if needed
									if isSameDate(firstDate: activity.startDate) {
											withAnimation {
												if activity.counterAmount == activity.counter {
													activity.isComplete = .complete
													activity.isCompleteString = activity.isComplete == .complete
													activity.complationTime = Date()
													removeNotification(for: activity.id)
												} else {
													activity.isComplete = .pending
													activity.isCompleteString = false
													activity.complationTime = nil
													removeNotification(for: activity.id)
													if notificationsEnabled  {
														scheduleNotification(
															for: activity,
															title: activity.taskType ?? .routine
														)
													}
												}
												updateOrCreateCurrentDay()
												attemptSaveContext(context: modelContext) { alert = $0 }
											}
									}
								}

					}
					.frame(maxWidth: .infinity, alignment: .leading)
					.padding(AppConstants.Spacing.small)
					.background(Color.black.opacity(0.1))
					.cornerRadius(AppConstants.Sizes.cornerRadius)
				}
				Divider()
                if let category = activity.category, category.count > 0  {
                    CateroyListView(categoryList: category)
                }
            }
            .cornerRadius(AppConstants.Sizes.cornerRadius)
            // Expanded Content
            if let notes = activity.notes, !notes.isEmpty, isExpanded {
                Divider()
                SubTextView(title: notes, color: getTextColor(for: resolvedColor(for: activity.colorHex)))
            }
        }
        .padding(AppConstants.Spacing.small)
        .background(resolvedColor(for: activity.colorHex))
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        .onTapGesture {
            withAnimation {
                if settingVModel.inAppHaptics {
                    triggerVibration(for: .impactOccurred)
                }
                
                isExpanded.toggle()
            }
        }
        
    }
    
    private func toggleCompletion() {
        withAnimation {
            if settingVModel.inAppHaptics {
                triggerVibration(for: .impactOccurred)
            }
            activity.isComplete = (activity.isComplete == .complete) ? .pending : .complete
            activity.isCompleteString = activity.isComplete == .complete ? true : false
			activity.counterAmount = (
				activity.isComplete == .complete
			) ? activity.counter : 0

            if activity.isCompleteString == true {
                activity.complationTime = Date()
				removeNotification(for: activity.id)
				
            } else {
                activity.complationTime = nil
				if notificationsEnabled {
					scheduleNotification(
						for: activity,
						title: activity.taskType ?? .routine
					)
				}
            }
            attemptSaveContext(context: modelContext) {  generatedAlert in
                alert = generatedAlert
            }
            updateOrCreateCurrentDay()
        }
    }
    private func updateOrCreateCurrentDay() {
        guard let _ = currentDay else {
			createNewCurrentDay(activities: activities, modelContext: modelContext) { newEasyDay in
				mainVModel.dayStatus = newEasyDay
			}
			return
		}
		let status = evaluateCompletionStatus(for: activities)
		mainVModel.dayStatus?.status = status
		mainVModel.dayStatus?.stateString = status == .none ? "None" : status.rawValue.capitalized

        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }

    // MARK: - Conditional Completion Toggle View
    @ViewBuilder
    private func conditionalCheckBox(for activity: ActivityTaskModel, on date: Date?) -> some View {
        // Only proceed if the activity has an end date
        if activity.endDate != nil {
            if let date = date {
                // 🔹 Show .pending if the date is in the future, else show actual completion status
                CheckBoxIconView(iconName: date > Date() ? .pending : activity.isComplete)
                    .onTapGesture {
                        guard isCurrentWeekDay(weeks: activity.daysOfWeek ?? "") else { return }
                        
						withAnimation {
                        if isSameDate(firstDate: date) {
                                if userDefaultsDateIsToday() {
                                    toggleCompletion()
                                } else {
									let userDefaults = UserDefaults.standard
									let currentDate = Date()
									mainVModel.fetchCurrentDayActivity(modelContext: modelContext)
									userDefaults.set(currentDate, forKey: AppConstants.UserDefault.AppStorage.currentDate)
                                }

                        } else {
							let userDefaults = UserDefaults.standard
							let currentDate = Date()
							mainVModel.fetchCurrentDayActivity(modelContext: modelContext)
							userDefaults.set(currentDate, forKey: AppConstants.UserDefault.AppStorage.currentDate)
                        }
                    }
					}
            } else {
                // 🔹 No specific date provided — fallback to base logic
                CheckBoxIconView(iconName: activity.isComplete)
                    .onTapGesture {
                        guard isCurrentWeekDay(weeks: activity.daysOfWeek ?? "") else { return }
                        
                        withAnimation {
                            if userDefaultsDateIsToday() {
                                toggleCompletion()
                            } else {
								let userDefaults = UserDefaults.standard
								let currentDate = Date()
								mainVModel.fetchCurrentDayActivity(modelContext: modelContext)
								userDefaults.set(currentDate, forKey: AppConstants.UserDefault.AppStorage.currentDate)
                            }
                        }
                    }
            }
        }
    }
    
}

