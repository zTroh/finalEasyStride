//
//  CalendarComplatedActivityListView.swift
//  EasyStride
//
//  Created by Zlanny on 4/15/25.
//

import SwiftUI
import SwiftData

struct CalendarComplatedActivityListView: View {
    let currentActivities: [ActivityTaskModel]
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    var calendarNagivationPage: CalendarNavigationPage
    private let textGridItem = Array(repeating: GridItem(.flexible()), count: 1)
    var body: some View {
        LazyVGrid(columns: textGridItem) {
            ForEach(currentActivities) { activity in
                CalendarComplatedActivityCellView(settingVModel: settingVModel, colorScheme: colorScheme, activity: activity, calendarNagivationPage: calendarNagivationPage)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

//#Preview {
//    CalendarComplatedActivityListView()
//}
