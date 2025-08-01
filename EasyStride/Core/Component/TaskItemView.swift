//
//  TodayActivityItemView.swift
//  EasyStride
//
//  Created by Zlanny on 1/29/25.
//

import SwiftUI

struct TaskItemView: View {
    /// The activity data model being displayed.
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    let activity: ActivityTaskModel
    let activities: [ActivityTaskModel]
    let currentDay: EasyStride?
    var date: Date? = nil
    // MARK: - Body
    var body: some View {
        ZStack {
            if activity.taskType == .reminder {
                ToDayReminderCellView(settingVModel: settingVModel,activity: activity, activities: activities, currentDay: currentDay)
            } else {
                TodayRoutineCellView(settingVModel: settingVModel, activity: activity,activities: activities, currentDay: currentDay, date: date)
            }
        }
    }
}
//
//#Preview {
//    TodayActivityItemView()
//}
