//
//  ToDayReminderCellView.swift
//  EasyStride
//
//  Created by Zlanny on 1/29/25.
//
import SwiftUI
import SwiftData

/// A view representing a single reminder task for today's date.
/// This includes task title, notes, completion checkbox, and category tags.
struct ToDayReminderCellView: View {
    // MARK: - Environment & Dependencies
    @State var settingVModel: SettingViewModel
    let activity: ActivityTaskModel
    let activities: [ActivityTaskModel]
    let currentDay: EasyStride?
    
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(\.modelContext) private var modelContext: ModelContext
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    @Environment(\.presentationMode) var presentationMode
    // MARK: - View States
    @State private var isExpanded: Bool = true
    @State private var alert: AppAlert?
    
    // MARK: - View Body
    var body: some View {
        VStack(alignment: .leading) {
            // MARK: Main Cell Layout
            VStack {
                HStack(alignment: .top, spacing: AppConstants.Spacing.small) {
                    StatusIndicatorView(color: AppConstants.Colors.reminder)
                    
                    // Reminder title + notes + time
                    ReminderDetailsView(
                        title: activity.activityText,
                        note: activity.notes,
                        status: activity.isComplete,
                        date: activity.startDate,
                        time: activity.startTime,
                        color: getTextColor(for: resolvedColor(for: activity.colorHex)),
                        lineLimit: true
                    )
                    
                    // Completion checkbox
                    CheckBoxIconView(iconName: activity.isComplete)
                        .frame(maxHeight: .infinity)
                        .onTapGesture {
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
                // Category pills
                if let category = activity.category, !category.isEmpty {
                    CateroyListView(categoryList: category)
                }
            }
            
            // MARK: Expandable Notes
            if let notes = activity.notes, !notes.isEmpty, isExpanded {
                Divider()
                SubTextView(title: notes, color: getTextColor(for: resolvedColor(for: activity.colorHex)))
            }
        }
        .padding(AppConstants.Padding.small)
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
    
    // MARK: - Completion Logic
    private func toggleCompletion() {
        withAnimation {
            if settingVModel.inAppHaptics {
                triggerVibration(for: .impactOccurred)
            }

            // Toggle the completion status manually
            if activity.isComplete == .complete {
                activity.isComplete = .pending
                activity.isCompleteString = false
                activity.complationTime = nil
				activity.counterAmount = 0
                if notificationsEnabled {
					scheduleNotification(
						for: activity,
						title: activity.taskType ?? .routine
					)
                }
            } else {
                activity.isComplete = .complete
                activity.isCompleteString = true
                activity.complationTime = Date()
				activity.counterAmount = activity.counter
				removeNotification(for: activity.id)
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
}
