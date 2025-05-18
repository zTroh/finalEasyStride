//
//  CalendarSelectedListView.swift
//  EasyStride
//
//  Created by Zlanny on 4/15/25.
//

import SwiftUI

struct CalendarSelectedListView: View {
    let currentActivities: [ActivityTaskModel]
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    let date: Date?
    private let textGridItem = Array(repeating: GridItem(.flexible()), count: 1)
    var body: some View {
        LazyVGrid(columns: textGridItem) {
            ForEach(currentActivities) { activity in
                CalendarTodayActivityCellView(activity: activity, currentDay: mainVModel.dayStatus, colorScheme: colorScheme, mainVModel: mainVModel, settingVModel: settingVModel)
            }
            
        }
        .frame(maxWidth: .infinity)
    }
}

//#Preview {
//    CalendarSelectedListView()
//}
