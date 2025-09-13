//
//  HomeScreenActivityReminderView.swift
//  EasyStride
//
//  Created by Zlanny on 3/13/25.
//

import SwiftUI

struct DisplayTodayActivityDetailView: View {
    let title: String
    let note: String?
    let status: CompletionStatus
    let date: Date
    let time: Date?
    var color: Color = .white
    let activityStrikethrough: Bool
    /// Flag to determine whether to display the text in a larger size.
    var bigSize: Bool = false
    var body: some View {
        VStack(alignment: .leading) {
            VStack(alignment: .leading, spacing: 0){
                ActivityMainTextView(title: title,bigSize: bigSize, color: color)
                    .lineLimit(2)
                    .strikethrough(status == .complete && activityStrikethrough ? true : false)
            } // END OF VSTACK
            .padding(.bottom, AppConstants.Spacing.small)
            
            if let time = time {
                SubTextView(title: "\(status == .complete ? "Complated:" : "Start:") \(dayOfWeek(from: date)) - \(getTime(from: time))",bigZise: bigSize, color: color)
            }
            
        } // END OF CONTAINER VSTACK
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    DisplayTodayActivityDetailView(
        title: "go to the gym",
        note: "",
        status: .complete,
        date: Date(),
        time: Date(),
        activityStrikethrough: true
    )
}
