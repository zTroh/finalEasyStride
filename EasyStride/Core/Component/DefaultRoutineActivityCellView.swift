//
//  DefaultRoutineActivityView.swift
//  EasyStride
//
//  Created by Zlanny on 4/19/25.
//

import SwiftUI

struct DefaultRoutineActivityCellView: View {
	@State var settingVModel: SettingViewModel
	let activity: RoutineDataModel
	let selectedDate: Date
	let colorScheme: ColorScheme
	var calendarNagivationPage: CalendarNavigationPage
	@State private var isExpanded: Bool = true
	var body: some View {

		if #available(iOS 26.0, *) {
			VStack(alignment: .leading){
				VStack {
					HStack(spacing: AppConstants.Spacing.small) {
						StatusIndicatorView(color: indicatorColor(activityType: .routine))
						DefaultRoutineDetailsView(title: activity.activityText, note: activity.notes, time: activity.time, selectedDate: selectedDate, color:  noteColor())
						CheckBoxIconView(
							iconName: isDateOder(
								firstDate: selectedDate
							) ? .xmardown : .pending)
					}
					if let counter = activity.counter, counter > 0 {
						Divider()
						HStack {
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
					SubTextView(title: notes, color: noteColor())
					Divider()
						.transition(.move(edge: .top).combined(with: .opacity))
				}
			}.modifier(
				CalendarGlassEffectModify(
					color: glassTintColor(),
					isGlass: calendarNagivationPage == .week)
			)
			.onTapGesture {
				if activity.notes?.isEmpty == false {
					withAnimation {
						isExpanded.toggle()
					}
				}
			}
		} else {
			VStack(alignment: .leading){
				VStack {
					HStack(spacing: AppConstants.Spacing.small) {
						StatusIndicatorView(color: AppConstants.Colors.routine)
						DefaultRoutineDetailsView(title: activity.activityText, note: activity.notes, time: activity.time, selectedDate: selectedDate, color:  noteColorNonGlass())
						CheckBoxIconView(iconName: .pending)
					}
					if let counter = activity.counter, counter > 0 {
						Divider()
						HStack {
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
				opacity: backgroundOpacity())
			.onTapGesture {
				if activity.notes?.isEmpty == false {
					withAnimation {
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
//    DefaultRoutineActivityView()
//}

