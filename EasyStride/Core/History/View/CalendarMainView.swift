//
//  HistoryView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

import SwiftUI
import SwiftUINavigationTransitions


struct CalendarMainView: View {
    // MARK: - State
	@Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
	@Environment(\.colorScheme) private var colorScheme: ColorScheme
    @State private var path: [CalendarNavigationPage] = []
	@State private var page: CalendarNavigationPage = .week
//    @State private var showTaskViewSheet = false
    @State private var monthManager = MonthManager()
    
    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
				if page == .week {
					CalendarWeeklyMainView(path: $path)
				} else {
					CalendarMainMonthView(path: $path)
				}
            }
			.environment(monthManager)
			.toolbar {
				if #unavailable(iOS 26.0) {
					ToolbarItem(placement: .topBarTrailing) {
						HapticToolbarButton(inAppHaptics: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor, iconView: {
							HeaderIconView(
								iconName: AppConstants.IconNames.CreateActivitePlusIcon,
								color: settingVModel.selectedAccentColor,showsBackground: false
							)
						}) {
	//						showTaskViewSheet.toggle()
						}
					} // END OF TOOLBARITEM
					ToolbarItem(placement: .principal) {
						CalendarNavePageView(enableVibration: settingVModel.inAppHaptics,currentPage: $page, color: settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black)
					}
				} else {
					ToolbarItem(placement: .navigationBarTrailing) {
						CalendarNavePageView(enableVibration: settingVModel.inAppHaptics,currentPage: $page, color: settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black)
					}
				}
			}
        }

    }
    
}

#Preview {
    
    CalendarMainView()
}



// MARK: - View State Enum

