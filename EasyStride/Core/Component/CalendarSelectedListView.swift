//
//  CalendarSelectedListView.swift
//  EasyStride
//
//  Created by Zlanny on 4/15/25.
//

import SwiftUI
import SwiftData

struct CalendarSelectedListView: View {
    let currentActivities: [ActivityTaskModel]
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    // Fetch today's activities from SwiftData
    @Query(filter: ActivityTaskModel.allCurrentActivityiesWithSpontaneous()) private var activities: [ActivityTaskModel]
    let date: Date?
    var calendarNagivationPage: CalendarNavigationPage
    private let textGridItem = Array(repeating: GridItem(.flexible()), count: 1)
    var body: some View {
        LazyVGrid(columns: textGridItem) {
            ForEach(currentActivities) { activity in
                CalendarTodayActivityCellView(
                    activity: activity,
                    activities: activities,
                    currentDay: mainVModel.dayStatus,
                    colorScheme: colorScheme,
                    calendarNagivationPage: calendarNagivationPage, mainVModel: mainVModel,
                    settingVModel: settingVModel
                )
            }
            
        }
        .frame(maxWidth: .infinity)
    }
}

//#Preview {
//    CalendarSelectedListView()
//}
