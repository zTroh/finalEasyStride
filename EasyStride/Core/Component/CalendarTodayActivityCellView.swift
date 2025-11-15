//
//  CalendarTodayActivityItemView.swift
//  EasyStride
//
//  Created by Zlanny on 4/13/25.
//

import SwiftUI
import SwiftData

struct CalendarTodayActivityCellView: View {
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true
    let activity: ActivityTaskModel
    let activities: [ActivityTaskModel]
    let currentDay: EasyStride?
    let colorScheme: ColorScheme
    var calendarNagivationPage: CalendarNavigationPage
    @State var mainVModel: MainViewModel
    @State var settingVModel: SettingViewModel
    @Environment(\.modelContext) private  var modelContext: ModelContext
    @State private var isExpanded: Bool = true
    @State private var alert: AppAlert?
    var body: some View {
        if #available(iOS 26.0, *) {
            VStack(alignment: .leading){
                VStack {
                    HStack(spacing: AppConstants.Spacing.small) {
                        StatusIndicatorView(
                            color: indicatorColor(
                                activityType: activity.taskType ?? .today
                            )
                        )

                        CalendarActivityDetailView(title:activity.activityText, note: activity.notes, status: activity.isComplete, time: activity.isComplete == .complete ? activity.complationTime : activity.startTime, dayWeek: activity.startTime,color: noteColor())
                        CheckBoxIconView(iconName: activity.isComplete)
                            .onTapGesture {
                                if isSameDate(firstDate: activity.startDate) {
                                    toggleCompletion()
                                }
                            }
                        
                    }
					Divider()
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
                // Expanded Content
                if let notes = activity.notes, !notes.isEmpty, isExpanded {
                    Divider()
                    SubTextView(title: notes, color: noteColor())
                }
            }
            .modifier(
                CalendarGlassEffectModify(
                    color: glassTintColor(),
                    isGlass: calendarNagivationPage == .week)
            )
            .onTapGesture {
                withAnimation {
                    if settingVModel.inAppHaptics {
                        triggerVibration(for: .impactOccurred)
                    }
                    isExpanded.toggle()
                }
            }
        } else {
            VStack(alignment: .leading){
                VStack {
                    HStack(spacing: AppConstants.Spacing.small) {
                        StatusIndicatorView(color: indicatorColor(
                            activityType: activity.taskType ?? .today
                        ))

                        CalendarActivityDetailView(title:activity.activityText, note: activity.notes, status: activity.isComplete, time: activity.isComplete == .complete ? activity.complationTime : activity.startTime, dayWeek: activity.startTime,color: noteColorNonGlass())
                        CheckBoxIconView(iconName: activity.isComplete)
                            .onTapGesture {
                                if isSameDate(firstDate: activity.startDate) {
                                    toggleCompletion()
                                }
                            }
                    }
					Divider()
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
                
                // Expanded Content
                if let notes = activity.notes, !notes.isEmpty, isExpanded {
                    Divider()
                    SubTextView(title: notes, color: noteColorNonGlass())
                }
            }
            .activityBackgroundWithOverlay(
                resolvedColor: resolvedColor(for: activity.colorHex),
                strokeColor: resolvedColor(for: activity.colorHex),
                opacity: backgroundOpacity()
            )
            .onTapGesture {
                withAnimation {
                    if settingVModel.inAppHaptics {
                        triggerVibration(for: .impactOccurred)
                    }
                    isExpanded.toggle()
                }
            }
        }
        
    }
    
	private func backgroundOpacity() -> Double {
		if calendarNagivationPage == .week {
			return settingVModel.taskTransparency ? AppConstants.OpacityTests.background : 9
		} else {
			return 9
		}
	}
	private func noteColor() -> Color {
		let isSystem = settingVModel.selectedBackgroundColor == .system
		let isDark = isSystem ? (colorScheme == .dark) : (settingVModel.backgroundColor() == .dark)

		if calendarNagivationPage == .week {
			if settingVModel.taskTransparency {
				if settingVModel.changeBackgroundColorOnSwipe {
					return isDark ? .white : .black
				} else {
					// Use the app's background color when not changing on swipe
					return isDark ? .white : .black
				}
			} else {
				return getTextColor(for: resolvedColor(for: activity.colorHex))
			}
		} else {
			return getTextColor(for: resolvedColor(for: activity.colorHex))
		}
	}
	private func noteColorNonGlass() -> Color {
		return settingVModel.changeBackgroundColorOnSwipe ? getTextColor(for: settingVModel.backgroundColorf) : getTextColor(for: resolvedColor(for: activity.colorHex))
	}

	private func glassTintColor() -> Color {

		if calendarNagivationPage == .week {
			return settingVModel.taskTransparency ? .clear : resolvedColor(for: activity.colorHex)
		} else {
			return resolvedColor(for: activity.colorHex)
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
            if activity.isComplete == .complete {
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
}

//#Preview {
//    CalendarTodayActivityItemView()
//}
