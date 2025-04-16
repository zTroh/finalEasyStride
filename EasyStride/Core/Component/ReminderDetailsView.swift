//
//  ReminderDetailsView.swift
//  EasyStride
//
//  Created by Zlanny on 12/25/24.
//

import SwiftUI
// MARK: - ReminderDetailsView
/// A reusable view for displaying the details of a reminder.
struct ReminderDetailsView: View {
    let title: String
    let note: String?
    let status: CompletionStatus
    let date: Date
    let time: Date?
    var color: Color = .white
    var lineLimit: Bool = false
    /// Flag to determine whether to display the text in a larger size.
    var bigSize: Bool = false
    var body: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
            VStack(alignment: .leading, spacing: 0){
            // Reminder Title with completion status
            MainTextView(title: title,bigSize: bigSize, color: color)
                .lineLimit(nil)
                .strikethrough( status == .complete)
                if let notes = note, !notes.isEmpty {
                    SmallImageView(iconName: AppConstants.IconNames.textAppend, color: color)
                }
        }
            if let time = time {
                SubTextView(title: "Starting: \(dayOfWeek(from: date)) - \(getTime(from: time)) ",bigZise: bigSize, color: color)
                SubTextView(title: "Ending: \(dayOfWeek(from: date)) - \(getMonthAndYear(from: time))",bigZise: bigSize, color: color)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    ReminderDetailsView(title: "go to the gym", note: "", status: .complete, date: Date(), time: Date())
    ReminderDetailsView(title: "go to the gym", note: "", status: .pending, date: Date(), time: Date())
}
