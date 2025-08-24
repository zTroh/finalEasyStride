//
//  CalendarDefaultSectionView.swift
//  EasyStride
//
//  Created by Zlanny on 4/13/25.
//

import SwiftUI

struct CalendarDefaultSectionView: View {
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    let title: String
    let activities: [RoutineDataModel]
    let date: Date?
    var color: Color
    var showTitle: Bool = false
    var calendarNagivationPage: CalendarNavigationPage
    var body: some View {
        if activities.isEmpty { return AnyView(EmptyView()) } // Avoid unnecessary rendering
        
        return AnyView(
                // 📍 Activity List Content
            VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
                    if showTitle {
                        SubHeaderTitleView(title: date != nil ? title : "\(activities.first?.startDate.formatMonthDay() ?? "")",color: color)
                    }

                    ForEach(activities) { activity in
                        DefaultRoutineActivityCellView(
                            settingVModel: settingVModel,
                            activity: activity,
                            selectedDate: date ?? Date(),
                            colorScheme: colorScheme,
                            calendarNagivationPage: calendarNagivationPage
                        )
                    }
                
            }
                .animation(.easeInOut, value: activities.count) // Smooth animation when items change
        )
    }
}

//#Preview {
//    CalendarDefaultSectionView()
//}
