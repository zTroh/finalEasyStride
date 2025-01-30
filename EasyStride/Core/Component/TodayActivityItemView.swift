//
//  TodayActivityItemView.swift
//  EasyStride
//
//  Created by Zlanny on 1/29/25.
//

import SwiftUI

struct TodayActivityItemView: View {
    /// The activity data model being displayed.
    let activity: ActivityTaskModel
    let currentDay: EasyStride?
    // MARK: - Body
    var body: some View {
        ZStack {
            if activity.taskType == .reminder {
                ToDayReminderCellView(activity: activity, currentDay: currentDay)
            } else {
                TodayRoutineCellView(activity: activity, currentDay: currentDay)
            }
        }
    }
}
//
//#Preview {
//    TodayActivityItemView()
//}
