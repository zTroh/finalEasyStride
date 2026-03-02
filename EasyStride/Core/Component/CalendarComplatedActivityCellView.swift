//
//  CalendarComplatedActivityCellView.swift
//  EasyStride
//
//  Created by Zlanny on 4/15/25.
//

import SwiftUI

struct CalendarComplatedActivityCellView: View {
    @State var settingVModel: SettingViewModel
    let colorScheme: ColorScheme
    let activity: ActivityTaskModel
    var calendarNagivationPage: CalendarNavigationPage
    @State private var isExpanded: Bool = true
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
                        CalendarActivityDetailView(title:activity.activityText, note: activity.notes, status: activity.isComplete, time: activity.isComplete == .complete ? activity.complationTime : activity.startTime, dayWeek: activity.startTime, color: noteColor())
                        CheckBoxIconView(iconName: .complete)
                    }
					if let counter = activity.counter, counter > 0 {
						Divider()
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

						.frame(maxWidth: .infinity, alignment: .leading)
						.padding(AppConstants.Spacing.small)
						.background(Color.black.opacity(0.1))
						.cornerRadius(AppConstants.Sizes.cornerRadius)
					}

                    if let category = activity.category, category.count > 0  {
                        CateroyListView(categoryList: category)
                    }
                }
                // Expanded Content
                if let notes = activity.notes, !notes.isEmpty, isExpanded {
                    Divider()
                    SubTextView(title: notes, color: noteColor())
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .modifier(
                CalendarGlassEffectModify(
                    color: glassTintColor(),
                    isGlass: calendarNagivationPage == .week)
            )
            .onTapGesture {
				if activity.notes?.isEmpty == false {
					withAnimation {
						if settingVModel.inAppHaptics {
							triggerVibration(for: .impactOccurred)
						}
						isExpanded.toggle()
					}
				}
            }
            
        } else {
            VStack(alignment: .leading){
                VStack {
                    HStack(spacing: AppConstants.Spacing.small) {
                        StatusIndicatorView(
                            color: indicatorColor(
                                activityType: activity.taskType ?? .today
                            )
                        )
                        CalendarActivityDetailView(title:activity.activityText, note: activity.notes, status: activity.isComplete, time: activity.isComplete == .complete ? activity.complationTime : activity.startTime, dayWeek: activity.startTime, color: noteColorNonGlass())
                        CheckBoxIconView(iconName: .complete)
                    }
					if let counter = activity.counter, counter > 0 {
						Divider()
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

						.frame(maxWidth: .infinity, alignment: .leading)
						.padding(AppConstants.Spacing.small)
						.background(Color.black.opacity(0.1))
						.cornerRadius(AppConstants.Sizes.cornerRadius)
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
				if activity.notes?.isEmpty == false {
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
    
}

//#Preview {
//    CalendarComplatedActivityCellView()
//}

