//
//  AutoScrollWeekView.swift
//  EasyStride
//
//  Created by Zlanny on 8/2/25.
//

import SwiftUI

struct AutoScrollWeekView: View {
    @Binding var showSheet: Bool
    @Binding var selectedDay: EasyStride?
    let activities: [ActivityTaskModel]
    let routines: [RoutineDataModel]
    let days: [EasyStride]
    var enableVibration: Bool
    var onDayTapped: (() -> Void)? = nil
    
    var body: some View {
        HStack() {
            ForEach(days, id: \.self) { dayModel in
                WeekDayView(day: dayModel, selectedDay: $selectedDay,activities: activities, routines: routines) {
                    selectDay(dayModel)
                }
                
            }
        }
    }
    
    /// Handles selection logic with optimized animations
    private func selectDay(_ day: EasyStride) {
        guard selectedDay != day else { return } // Prevents unnecessary updates
        if enableVibration {
            triggerVibration(for: .impactOccurred)
        }
        selectedDay = day
        showSheet.toggle()
        onDayTapped?()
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
    AutoScrollWeekView(showSheet: .constant(false), selectedDay: .constant(mockDay), activities: [], routines: [], days: [mockDay], enableVibration: false)
}
