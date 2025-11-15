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
