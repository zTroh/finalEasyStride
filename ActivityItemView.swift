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
    /// Tracks the size of the checkbox view for animations.
    @State private var checkBoxSize: CGSize = .zero
    // MARK: - Body
    var body: some View {
        ZStack {
            if activity.taskType == .reminder {
                DisplayReminderCellView(activity: activity, currentDay: currentDay)
            } else {
                DisplayRoutineCellView(activity: activity, currentDay: currentDay)
            }
        }
    }
    
}
//
//#Preview {
//    ActivityItemView()
//}
