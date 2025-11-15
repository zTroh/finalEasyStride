//
//  HistoryView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

import SwiftUI
import SwiftData
import SwiftUINavigationTransitions


struct CalendarMainView: View {
	@Query private var category: [CategoryModel] // ✅ Live query for saved EasyStride
    // MARK: - State
	@Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
	@Environment(\.colorScheme) private var colorScheme: ColorScheme
    @State private var path: [CalendarNavigationPage] = []
	@State private var page: CalendarNavigationPage = .week
//    @State private var showTaskViewSheet = false
	@State private var categorySelected: CategoryModel? = nil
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
			.navigationBarTitleDisplayMode(.inline)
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
						CalendarNavePageView(enableVibration: settingVModel.inAppHaptics,currentPage: $page)
					}
				} else {
					ToolbarItem(placement: .topBarTrailing) {
						CalendarNavePageView(enableVibration: settingVModel.inAppHaptics,currentPage: $page)
					}
				}

				if !category.isEmpty {
					ToolbarItem(placement: .topBarLeading) {
						Menu {
							Button {
								categorySelected = nil
							} label: {
								HStack {
									Image(systemName: AppConstants.IconNames.lineHorizontalDecrease)
									Text("All options")
								}
							}
							Divider()
							ForEach(category) { category in
								Button {
									categorySelected = category
								} label: {
									HStack {
										Image(systemName: category.icon)
											.tint(resolvedColor(for: category.colorHex))
										Text(category.name)
											.tint(resolvedColor(for: category.colorHex))
									}
								}
							}
						} label: {
							HStack {
								HeaderIconView(
									iconName: categorySelected?.icon ?? AppConstants.IconNames.lineHorizontalDecrease,
									color: categorySelected != nil ? resolvedColor(for: categorySelected!.colorHex) : settingVModel.selectedAccentColor,
									showsBackground: false
								)
								if categorySelected != nil {
									Text(categorySelected?.name ?? "All options")
										.lineLimit(1)
										.frame(width: 100)
								}
							}
						}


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


