//
//  CategoryReminderView.swift
//  EasyStride
//
//  Created by Zlanny on 4/21/25.
//

import SwiftUI
import SwiftData

struct CategoryReminderView: View {
	@AppStorage(AppConstants.UserDefault.AppStorage.notificationsEnabled) var notificationsEnabled: Bool = true
	@State var settingVModel: SettingViewModel
	let reminder: ActivityTaskModel
	let activities: [ActivityTaskModel]
	let modelController: ModelContext
	var showChecked: Bool = true
	@Environment(\.colorScheme) private var colorScheme: ColorScheme
	@State var mainVModel: MainViewModel
	@State private var isExpanded: Bool = true
	@State private var alert: AppAlert?

	var body: some View {
		VStack(alignment: .leading) {
			// MARK: Main Cell Layout
			VStack   {
				HStack(alignment: .top, spacing: AppConstants.Spacing.small) {
					StatusIndicatorView(
						color: indicatorColor(activityType: .reminder)
					)
					// Reminder title + notes + time
					CategoryReminderDetailsView(
						title: reminder.activityText,
						note: reminder.notes,
						endingTime: reminder.startDate,
						startTime: (
							reminder.isComplete == .complete ? reminder.complationTime : reminder.startDate
						) ?? Date(),
						complated: reminder.isComplete,
						color: getTextColor(
							for: resolvedColor(for: reminder.colorHex)
						)
					)

					if showChecked {
						CheckBoxIconView(iconName: reminder.isComplete)
							.frame(maxHeight: .infinity)
							.onTapGesture {
								if isSameDate(firstDate: reminder.startDate) {
									toggleCompletion()
								} else {
									alert = AppAlert(title: "Invalid Date", message: "Cant complete task on a date that has passed or is in the future", cancelText: "Got it")
								}
							}
					}
				}

				if let counter = reminder.counter, counter > 0 {
					Divider()
					HStack {
						let valueBinding = Binding<Int>(
							get: { reminder.counterAmount ?? 0 },
							set: { newValue in
								// Clamp to allowed range 0...counter
								let clamped = min(max(newValue, 0), counter)
								reminder.counterAmount = clamped
								attemptSaveContext(context: modelController) { alert = $0 }
							}
						)
						HStack() {
							let amount = reminder.counterAmount ?? 0
							ForEach(0..<counter, id: \.self) { index in
								let isActive = index < amount
								MainIconView(
									iconName: isActive ? AppConstants.IconNames.check : AppConstants.IconNames.xmark,
									color: isActive ? Color(AppConstants.Colors.checkStatusColor) : Color.gray
								)
								.animation(.easeInOut(duration: 0.2), value: amount)
							}
						}
						if isSameDate(firstDate: reminder.startDate) {
							Stepper("", value: valueBinding, in: 0...counter)
								.onChange(of: valueBinding.wrappedValue) {
									oldValue,
									newValue in
									// Respond to counter changes if needed
									withAnimation {
										if reminder.counterAmount == reminder.counter {
											reminder.isComplete = .complete
											reminder.isCompleteString = true
											reminder.complationTime = Date()
											reminder.counterAmount = reminder.counter
											removeNotification(for: reminder.id)
										} else {
											reminder.isComplete = .pending
											reminder.isCompleteString = false
											reminder.complationTime = nil
											removeNotification(for: reminder.id)
											if notificationsEnabled  {
												scheduleNotification(
													for: reminder,
													title: reminder.taskType ?? .routine
												)
											}
										}
										updateOrCreateCurrentDay()
										attemptSaveContext(
											context: modelController
										) { alert = $0
										}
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
				if let category = reminder.category, !category.isEmpty {
					CateroyListView(categoryList: category)
				}

			}
			// Expanded Content
			if let notes = reminder.notes, !notes.isEmpty, isExpanded {
				Divider()
				SubTextView(title: notes, color: getTextColor(for: resolvedColor(for: reminder.colorHex)))
			}

		}
		.reusableAlert($alert)
		.padding(AppConstants.Spacing.small)
		.background(resolvedColor(for: reminder.colorHex))
		.cornerRadius(AppConstants.Sizes.cornerRadius)
		.listRowInsets(.init(top: AppConstants.Spacing.small, leading: 16, bottom: 0, trailing: 16))
		.onTapGesture {
			if reminder.notes?.isEmpty == false {
				withAnimation {
					if settingVModel.inAppHaptics {
						triggerVibration(for: .impactOccurred)
					}
					isExpanded.toggle()
				}
			}
		}

	}
}
extension CategoryReminderView {

	private func toggleCompletion() {
		withAnimation {
			if settingVModel.inAppHaptics {
				triggerVibration(for: .impactOccurred)
			}
			reminder.isComplete = (reminder.isComplete == .complete) ? .pending : .complete
			reminder.isCompleteString = reminder.isComplete == .complete ? true : false
			reminder.counterAmount = (
				reminder.isComplete == .complete
			) ? reminder.counter : 0
			if reminder.isCompleteString == true {
				reminder.complationTime = Date()
				removeNotification(for: reminder.id)
			} else {
				reminder.complationTime = nil
				if notificationsEnabled {
					scheduleNotification(
						for: reminder,
						title: reminder.taskType ?? .routine
					)
				}
			}
			attemptSaveContext(context: modelController) {  generatedAlert in
				alert = generatedAlert
			}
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
//    CategoryReminderView()
//}
