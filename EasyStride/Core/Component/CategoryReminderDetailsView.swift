//
//  CategoryReminderDetailsView.swift
//  EasyStride
//
//  Created by Zlanny on 4/21/25.
//

import SwiftUI

struct CategoryReminderDetailsView: View {
    let title: String
    let note: String?
    let endingTime: Date
    let startTime: Date
    let complated: CompletionStatus
    var color: Color = .white
    var lineLimit: Bool = false
    /// Flag to determine whether to display the text in a larger size.
    var body: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
            VStack(alignment: .leading, spacing: 0){
            // Reminder Title with completion status
            ActivityMainTextView(title: title, color: color)
                .lineLimit(nil)
                if let notes = note, !notes.isEmpty {
                    SmallImageView(iconName: AppConstants.IconNames.textAppend, color: color)
                }
        }
            if complated == .complete {
                SubTextView(title: "Completed: \(dayOfWeek(from: endingTime)) - \(getTime(from: startTime))", color: color)
            } else {
                SubTextView(title: "Ending: \(dayOfWeek(from: endingTime)) - \(getMonthAndYear(from: endingTime))", color: color)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    CategoryReminderDetailsView(
        title: "go to the gym",
        note: "",
        endingTime: Date(),
        startTime: Date(),
        complated: .complete
    )
}
