//
//  CalendarMainMonthView.swift
//  EasyStride
//
//  Created by Zlanny on 7/31/25.
//

import SwiftUI

struct CalendarMainMonthView: View {
    // MARK: - Bindings
    @Bindable var mainVModel: MainViewModel
    @Bindable var settingVModel: SettingViewModel
    @Bindable var historyVModel: HistoryViewModel
    @Binding var path: [CalendarNavigationPage]
    
    @State private var showTaskViewSheet = false
    
    // MARK: - Properties
    var colorScheme: ColorScheme
    
    var body: some View {
        ZStack {
            // Background gradient or animation
            if shouldShowDarkBackground {
                BackgroundColor()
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
            if #unavailable(iOS 20.6) {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HapticToolbarButton(color: settingVModel.selectedAccentColor, iconView: {
                        HeaderIconView(
                            iconName: AppConstants.IconNames.CreateActivitePlusIcon,
                            color: settingVModel.selectedAccentColor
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
            HeaderTitleView(title: historyVModel.headerTitle(navPage: .month), bold: true)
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
    // Create mock view models
    let settingVM = SettingViewModel()
    let mainVM = MainViewModel()
    let historyVM = HistoryViewModel()
   let path: [CalendarNavigationPage] = []
    let colorScheme: ColorScheme = .light
    
    CalendarMainMonthView(mainVModel: mainVM, settingVModel: settingVM, historyVModel: historyVM, path: .constant(path), colorScheme: colorScheme)
}
