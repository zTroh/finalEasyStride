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
		let isSystem = settingVModel.selectedBackgroundColor == .system
		let isDark = isSystem ? (colorScheme == .dark) : (settingVModel.backgroundColor() == .dark)

		return settingVModel.changeBackgroundColorOnSwipe ? getTextColor(for: settingVModel.backgroundColorf) : getTextColor(for: resolvedColor(for: activity.colorHex))

	}
	private func glassTintColor() -> Color {
		let isSystem = settingVModel.selectedBackgroundColor == .system
		let isDark = isSystem ? colorScheme == .dark : settingVModel.backgroundColor() == .dark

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
            if activity.isComplete == .complete {
                activity.complationTime = Date()
                UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [activity.id.uuidString])
                UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [activity.id.uuidString])
            } else {
                activity.complationTime = nil
                if notificationsEnabled {
                    scheduleNotification(for: activity, titlle: activity.taskType ?? .routine)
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
            createNewCurrentDay(with: activity.isComplete)
            
            return
        }
        mainVModel.dayStatus?.status = evaluateCompletionStatus(for: activities)
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }
    
    /// Creates a new `EasyStride` instance for the current day with the given repeated activity.
    /// - Parameter repeated: The `RoutineDataModel` representing the repeated activity.
    private func createNewCurrentDay(with status: CompletionStatus) {
        // Get the current date
        let currentDate = Date()
        
        // Create a new `EasyStride` instance
        let newDay = EasyStride(
            date: currentDate,
            dayOfMonth: Calendar.current.component(.day, from: currentDate),
            status: evaluateCompletionStatus(for: activities),
            dateMarked: currentDate
        )
        // Insert the new `EasyStride` into the model context
        mainVModel.dayStatus = newDay
        modelContext.insert(newDay)
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }
    
}

//#Preview {
//    CalendarTodayActivityItemView()
//}
