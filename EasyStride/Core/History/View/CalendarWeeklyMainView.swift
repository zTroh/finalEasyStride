//
//  CalendarWeeklyMainView.swift
//  EasyStride
//
//  Created by Zlanny on 4/26/25.
//

import SwiftUI
import Foundation
import SwiftData
import CoreData

struct CalendarWeeklyMainView: View {
    // MARK: - Environment Objects
    @Environment(HistoryViewModel.self) private var historyVModel: HistoryViewModel
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(\.modelContext) private var modelContext: ModelContext    // MARK: - Caching
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    
    // MARK: - Bindings
    @Binding var path: [CalendarNavigationPage]

    // MARK: - State
    @State private var showTaskViewSheet = false
    @Namespace private var glassNamespace
    var body: some View {
        // Background gradient or animation
		if settingVModel.changeBackgroundColorOnSwipe {
			Color(settingVModel.backgroundColorf)
				.ignoresSafeArea()
		} else {
			if shouldShowDarkBackground {
				BackgroundColor()
			}
		}
        InfiniteWeeklyView(
            weekStart: Binding(get: { settingVModel.weekStart }, set: { settingVModel.weekStart = $0 }),
            modelContext: modelContext, colorScheme: colorScheme,
            selectedDay: Binding(
                get: { historyVModel.selectedDay },
                set: { historyVModel.selectedDay = $0 })
        )
        
        .sheet(isPresented: $showTaskViewSheet) {
			if #available(iOS 26.0, *) {
                TodayTasksView(mainVModel: mainVModel, settingVModel: settingVModel, historyVModel: historyVModel, colorScheme: colorScheme, modelContext: modelContext, autoOpenAddActivity: true)
                    .navigationTransition(.zoom(sourceID: "taskGlassNamespace", in: glassNamespace))
            } else {
                TodayTasksView(mainVModel: mainVModel, settingVModel: settingVModel, historyVModel: historyVModel, colorScheme: colorScheme, modelContext: modelContext, autoOpenAddActivity: true)
            }
        }
        .overlay(alignment: .bottomTrailing, content: {
			if #available(iOS 26.0, *) {
                CreateAllActivitiesView(displayReminder: $showTaskViewSheet, settingVModel: settingVModel, color: settingVModel.selectedAccentColor, )
                    .matchedTransitionSource(id: "taskGlassNamespace", in: glassNamespace)
                    .padding()
            }
        })
        
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
			if #unavailable(iOS 26.0) {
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
                CalendarNavePageView(enableVibration: settingVModel.inAppHaptics,currentPage: .week, color: settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black){ selected in
                    if selected == .month {
                        withAnimation {
                            path.append(.month)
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
    
}

#Preview {
    // Create a mock in-memory model container
    let container = try! ModelContainer(
        for: ActivityTaskModel.self, EasyStride.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let path: [CalendarNavigationPage] = [CalendarNavigationPage.week]

    CalendarWeeklyMainView( path: .constant(path))
        .modelContainer(container)
}

