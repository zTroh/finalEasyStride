//
//  CategoryRoutineView.swift
//  EasyStride
//
//  Created by Zlanny on 4/21/25.
//

import SwiftUI
import SwiftData

struct CategoryRoutineView: View {
	@AppStorage(AppConstants.UserDefault.AppStorage.notificationsEnabled) var notificationsEnabled: Bool = true
	@Environment(\.colorScheme) private var colorScheme: ColorScheme
	@State var settingVModel: SettingViewModel
	let routine: RoutineDataModel
	let activities: [ActivityTaskModel]
	var currentActivity: ActivityTaskModel?
	let modelController: ModelContext
	@State var mainVModel: MainViewModel
	@State private var isExpanded: Bool = true
	@State private var alert: AppAlert?
	var body: some View {
		VStack(alignment: .leading) {
			// MARK: Main Cell Layout
			VStack   {
				HStack(alignment: .top, spacing: AppConstants.Spacing.small) {
					StatusIndicatorView(color: indicatorColor(activityType: .routine))
					// Reminder title + notes + time
					CategoryRoutineDetailsView(title: routine.activityText, note: routine.notes, selectedDays: routine.selectedDays,endingTime: routine.endDate, color: getTextColor(for: resolvedColor(for: routine.colorHex)))
					// Right completion checkbox
					if userDefaultsDateIsToday() {
						if currentActivity != nil {
							CheckBoxIconView(iconName: currentActivity?.isComplete ?? .pending)
								.frame(maxHeight: .infinity)
								.onTapGesture {
									withAnimation {
										if userDefaultsDateIsToday(){
											toggleCompletion()
										}
									}
								}
						}
					} else {
						EmptyView()
					}

				}
				if let counter = routine.counter, counter > 0 {
					Divider()
					HStack {
						let valueBinding = Binding<Int>(
							get: { currentActivity?.counterAmount ?? 0
							},
							set: { newValue in
								// Clamp to allowed range 0...counter
								let clamped = min(max(newValue, 0), counter)
								currentActivity?.counterAmount = clamped
								attemptSaveContext(context: modelController) {
									alert = $0
								}
							}
						)
						HStack() {
							let amount = currentActivity?.counterAmount ?? 0
							ForEach(0..<counter, id: \.self) { index in
								let isActive = index < amount
								MainIconView(
									iconName: isActive ? AppConstants.IconNames.check : AppConstants.IconNames.xmark,
									color: isActive ? Color(AppConstants.Colors.checkStatusColor) : Color.gray
								)
								.animation(.easeInOut(duration: 0.2), value: amount)
							}
						}
						// Respond to counter changes if needed
						if let activity = currentActivity {
							Stepper("", value: valueBinding, in: 0...counter)
								.onChange(of: valueBinding.wrappedValue) {
									oldValue,
									newValue in

									withAnimation {
										if activity.counterAmount == activity.counter {
											activity.isComplete = .complete
											activity.isCompleteString =  true
											activity.complationTime = Date()
											removeNotification(for: activity.id)
											attemptSaveContext(context: modelController) {  generatedAlert in
												alert = generatedAlert
											}
											mainVModel.fetchCurrentDayActivity(modelContext: modelController)
											updateOrCreateCurrentDay()
										} else {
											activity.isComplete = .pending
											activity.isCompleteString = false
											activity.complationTime = nil
											removeNotification(for: activity.id)
										}
										attemptSaveContext(context: modelController) {  generatedAlert in
											alert = generatedAlert
										}
										mainVModel.fetchCurrentDayActivity(modelContext: modelController)
										updateOrCreateCurrentDay()
									}
								}
						}

					}
					.frame(maxWidth: .infinity, alignment: .leading)
					.padding(AppConstants.Spacing.small)
					.background(Color.black.opacity(0.1))
					.cornerRadius(AppConstants.Sizes.cornerRadius)
				}
				// Category pills

				if let category = routine.category, !category.isEmpty {
					CateroyListView(categoryList: category)
				}

			}
			// Expanded Content
			if let notes = routine.notes, !notes.isEmpty, isExpanded {
				Divider()
				SubTextView(title: notes, color: getTextColor(for: resolvedColor(for: routine.colorHex)))
			}
		}
		.padding(AppConstants.Spacing.small)
		.background(resolvedColor(for: routine.colorHex))
		.cornerRadius(AppConstants.Sizes.cornerRadius)
		.listRowInsets(.init(top: AppConstants.Spacing.small, leading: 16, bottom: 0, trailing: 16))
		.onTapGesture {
			if routine.notes?.isEmpty == false {
				withAnimation {
					if settingVModel.inAppHaptics {
						triggerVibration(for: .impactOccurred)
					}
					isExpanded.toggle() }
			}
		}
	}
}
extension CategoryRoutineView {
	private func toggleCompletion() {
		withAnimation {
			if settingVModel.inAppHaptics {
				triggerVibration(for: .impactOccurred)
			}
			currentActivity?.isComplete = (currentActivity?.isComplete == .complete) ? .pending : .complete
			currentActivity?.isCompleteString = currentActivity?.isComplete == .complete ? true : false
			if currentActivity?.isCompleteString == true {
				currentActivity?.counterAmount = currentActivity?.counter ?? 0
				currentActivity?.complationTime = Date()
				if let activity = currentActivity {
					removeNotification(for: activity.id)

				}

			} else {
				currentActivity?.counterAmount = 0
				currentActivity?.complationTime = nil
				if let activity = currentActivity, notificationsEnabled {
					scheduleNotification(
						for: activity,
						title: activity.taskType ?? .routine
					)
				}
			}
			attemptSaveContext(context: modelController) {  generatedAlert in
				alert = generatedAlert
			}
			mainVModel.fetchCurrentDayActivity(modelContext: modelController)
			updateOrCreateCurrentDay()
		}
	}
	private func updateOrCreateCurrentDay() {
		guard let _ = mainVModel.dayStatus else {
			createNewCurrentDay(activities: activities, modelContext: modelController) { newEasyDay in
				mainVModel.dayStatus = newEasyDay
			}
			return
		}
		let status = evaluateCompletionStatus(for: activities)
		mainVModel.dayStatus?.status = status
		mainVModel.dayStatus?.stateString = status == .none ? "None" : status.rawValue.capitalized

		attemptSaveContext(context: modelController) {  generatedAlert in
			alert = generatedAlert
		}
	}
}

//#Preview {
//    CategoryRoutineView(settingVModel: <#SettingViewModel#>, routine: <#RoutineDataModel#>, modelController: <#ModelContext#>, mainVModel: <#MainViewModel#>)
//}

