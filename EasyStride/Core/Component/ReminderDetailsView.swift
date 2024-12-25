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
    let status: CompletionStatus
    let date: Date
    let time: Date?

    var body: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
            // Reminder Title with completion status
            MainTextView(title: title, color: .white)
                .lineLimit(2)
                .strikethrough(status == .complete)
                .padding(.bottom, AppConstants.Spacing.small)

            // Reminder Date and Time
            SubTextView(title: getMonthAndYear(from: date), color: .white)
            SubTextView(title: getTime(from: time ?? Date()), color: .white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    ReminderDetailsView(title: "go to the gym", status: .complete, date: Date(), time: Date())
    ReminderDetailsView(title: "go to the gym", status: .pending, date: Date(), time: Date())
}
