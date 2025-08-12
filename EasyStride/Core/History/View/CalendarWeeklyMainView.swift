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
    
    // MARK: - Bindings
    @Bindable var mainVModel: MainViewModel
    @Bindable var settingVModel: SettingViewModel
    @Bindable var historyVModel: HistoryViewModel
    @Binding var path: [CalendarNavigationPage]
    
    // MARK: - Properties
    var colorScheme: ColorScheme
    var modelContext: ModelContext
    
    // MARK: - State
    @State private var showTaskViewSheet = false
    
    var body: some View {
        // Background gradient or animation
        if shouldShowDarkBackground {
            BackgroundColor()
        }
        InfiniteWeeklyView( weekStart: $historyVModel.weekStart, modelContext: modelContext, colorScheme: colorScheme,
                           selectedDay: Binding(
                            get: { historyVModel.selectedDay },
                            set: { historyVModel.selectedDay = $0})
                           
        )
        
        .sheet(isPresented: $showTaskViewSheet) {
            TodayTasksView(mainVModel: mainVModel, settingVModel: settingVModel, historyVModel: historyVModel, colorScheme: colorScheme, modelContext: modelContext)
        }
        .overlay(alignment: .bottomTrailing, content: {
            if #available(iOS 20.6, *) {
                CreateAllActivitiesView(displayReminder: $showTaskViewSheet, settingVModel: settingVModel, color: settingVModel.selectedAccentColor)
                    .padding()
            }
        })
        
        .navigationBarTitleDisplayMode(.inline)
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
                CalendarNavePageView(enableVibration: settingVModel.inAppHaptics,currentPage: .week, color: settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black){ selected in
                    if selected == .month {
                        withAnimation {
                            path.append(.month)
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
    
}

#Preview {
    // Create a mock in-memory model container
    let container = try! ModelContainer(
        for: ActivityTaskModel.self, EasyStride.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let path: [CalendarNavigationPage] = [CalendarNavigationPage.week]
    // Create a mock EasyStride for the current day
    let mockDay = EasyStride(
        date: Date(),
        dayOfMonth: Calendar.current.component(.day, from: Date()),
        status: .neutral,
        dateMarked: Date()
    )
    // Create mock view models
    let settingVM = SettingViewModel()
    let mainVM = MainViewModel()
    let historyVM = HistoryViewModel()
    CalendarWeeklyMainView(mainVModel: mainVM, settingVModel: settingVM, historyVModel: historyVM, path: .constant(path), colorScheme: .dark, modelContext: container.mainContext)
        .modelContainer(container)
}

