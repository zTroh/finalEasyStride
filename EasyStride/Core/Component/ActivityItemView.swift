//
//  ActivityItemView.swift
//  EasyStride
//
//  Created by Zlanny on 1/23/25.
//

import SwiftUI
import SwiftData

struct ActivityItemView: View {
    /// The activity data model being displayed.
    let activity: ActivityTaskModel
    let currentDay: EasyStride?
    let opacity: Bool
    var enableVibration: Bool
    let modelContext: ModelContext
    let weekStart: WeekStart
    
    @Binding var dayStatus: EasyStride?
    @Bindable var mainVModel: MainViewModel
    /// Tracks the size of the checkbox view for animations.
    @State private var checkBoxSize: CGSize = .zero
    // MARK: - Body
    var body: some View {
        ZStack {
            if activity.taskType == .reminder {
                DisplayReminderCellView(activity: activity, currentDay: currentDay, opacity: opacity)
            } else {
//                DisplayTodayActivityCellView(activity: activity, activities: [], currentDay: currentDay, opacity: opacity, enableVibration: enableVibration)
                DisplayTodayActivityCellView(
                    activity: activity,
                    activities: [],
                    currentDay: currentDay,
                    enableVibration: enableVibration,
                    weekStart: weekStart,
                    modelContext: modelContext,
					colorScheme: ColorScheme.dark,
                    activityStrikethrough: false,
                    mainVModel: mainVModel,
					settingVModel: SettingViewModel(),
                    dragOffset: .constant(.zero),
                    sidePosition: .constant(0)
                )
            }
        }
    }
    
}
//
//#Preview {
//    ActivityItemView()
//}
