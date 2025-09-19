//
//  CalendarMainMonthView.swift
//  EasyStride
//
//  Created by Zlanny on 7/31/25.
//

import SwiftUI
import SwiftData

struct CalendarMainMonthView: View {
    // MARK: - Environment Objects
    @Environment(HistoryViewModel.self) private var historyVModel: HistoryViewModel
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(\.modelContext) private var modelContext: ModelContext    // MARK: - Caching
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    
    // MARK: - Bindings
    @Binding var path: [CalendarNavigationPage]
    
    @State private var showTaskViewSheet = false
    
    var body: some View {
        ZStack(alignment: .top) {
            // Background gradient or animation
			if settingVModel.changeBackgroundColorOnSwipe {
				Color(settingVModel.backgroundColorf)
					.ignoresSafeArea()
			} else {
				if shouldShowDarkBackground {
					BackgroundColor()
				}
			}
            VStack(spacing: AppConstants.Spacing.small) {
                headerView()
                InfiniteMonthlyView(
                    showTaskViewSheet: $showTaskViewSheet,
                    historyVModel: historyVModel
                )
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
			if #unavailable(iOS 26.0) {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HapticToolbarButton(color: settingVModel.selectedAccentColor, iconView: {
                        HeaderIconView(
                            iconName: AppConstants.IconNames.CreateActivitePlusIcon,
                            color: settingVModel.selectedAccentColor,backGround: false
                        )
                    }) {
                        showTaskViewSheet.toggle()
                    }
                } // END OF TOOLBARITEM
            }
            ToolbarItem(placement: .principal) {
                CalendarNavePageView(enableVibration: settingVModel.inAppHaptics, currentPage: .month, color: settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black){ selected in
                    if selected == .week {
                        withAnimation {
                            path.removeAll()
                        }
                    }
                }
            }
        } // END OF TOOLBAR CONTAINER
		.toolbarBackground(.visible, for: .navigationBar)
		.toolbarBackground(
			settingVModel.changeBackgroundColorOnSwipe ? Color(settingVModel.backgroundColorf) : settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .clear : .white : settingVModel.backgroundColor() == .dark ? .clear : .white ,
			for: .navigationBar
		)
		.toolbarColorScheme(.dark, for: .navigationBar)
    }
    var shouldShowDarkBackground: Bool {
        if settingVModel.selectedBackgroundColor == .system {
            return colorScheme == .dark
        } else {
            return settingVModel.backgroundColor() == .dark
        }
    }
    @ViewBuilder
    private func headerView() -> some View {
        HStack {
            HeaderTextView(title: historyVModel.headerTitle(navPage: .month), bold: true)
            Spacer()
            
            if historyVModel.currentMonthOffset != 0 {
                BackToCurrentMonthButtonView(mainVModel: mainVModel, settingVModel: settingVModel, historyVModel: historyVModel, colorScheme: colorScheme)
            }
        }
        .padding(.horizontal)
        .frame(maxHeight: 50)
    }
}


#Preview {
    let container = try! ModelContainer(for: ActivityTaskModel.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let path: [CalendarNavigationPage] = []
    
    CalendarMainMonthView(path: .constant(path))
        .environment(SettingViewModel()) // Inject the settings environment.
        .environment(
            HistoryViewModel(settingViewModel: SettingViewModel())
        ) // Inject the history environment.
        .environment(MainViewModel()) // Inject the mainView environment.
        .modelContainer(container)
}
