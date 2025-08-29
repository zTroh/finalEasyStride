//
//  NonAutoScrollWeekView.swift
//  EasyStride
//
//  Created by Zlanny on 8/2/25.
//

import SwiftUI

struct NonAutoScrollWeekView: View {
    @Binding var showSheet: Bool
    @Binding var selectedDay: EasyStride?
    let activities: [ActivityTaskModel]
    let routines: [RoutineDataModel]
    let day: EasyStride
    var enableVibration: Bool
    
    var body: some View {
        ReusableDayView(day: day, selectedDay: $selectedDay, activities: activities, routines: routines,    useCircleIndicator: false, allowDeselectOnTap: false, autoSelectOnTap: true)
            .onAppear {
                if day.isToday && selectedDay == nil {
                    selectedDay = day
                }
            }
    }
}

#Preview {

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
    let historyVM = HistoryViewModel(settingViewModel: SettingViewModel())
    NonAutoScrollWeekView(showSheet: .constant(false), selectedDay: .constant(mockDay), activities: [], routines: [], day: mockDay, enableVibration: true)
}
