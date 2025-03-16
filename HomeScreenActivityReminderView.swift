//
//  HomeScreenActivityReminderView.swift
//  EasyStride
//
//  Created by Zlanny on 3/13/25.
//

import SwiftUI

struct HomeScreenActivityReminderView: View {
    let title: String
    let note: String?
    let status: CompletionStatus
    let date: Date
    let time: Date?
    var color: Color = .white
    /// Flag to determine whether to display the text in a larger size.
    var bigSize: Bool = false
    var body: some View {
        VStack(alignment: .leading) {
            VStack(alignment: .leading, spacing: 0){
                // Reminder Title with completion status
                MainTextView(title: title,bigSize: bigSize, color: color)
                    .lineLimit(2)
                    .strikethrough( status == .complete)
            }
            .padding(.bottom, AppConstants.Spacing.small)
            
            if let time = time {
                SubTextView(title: "\(status == .complete ? "Complated:" : "Start:") \(getTime(from: time))",bigZise: bigSize, color: color)
            }
            
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    HomeScreenActivityReminderView(title: "go to the gym", note: "", status: .complete, date: Date(), time: Date())
}
