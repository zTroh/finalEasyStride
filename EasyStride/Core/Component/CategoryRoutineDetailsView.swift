//
//  CategoryRoutineDetailsView.swift
//  EasyStride
//
//  Created by Zlanny on 4/21/25.
//

import SwiftUI

struct CategoryRoutineDetailsView: View {
    let title: String
    let note: String?
    let selectedDays: String
    let endingTime: Date?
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
            VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
                SubTextView(
                    title: "\(selectedDays.count > 1 ? "Days:" : "Day:") \(sortedAndFormattedSelectedDays(selectedDays))",
                    color: color
                )
                if let time = endingTime {
                    SubTextView(title: "Ending: \(dayOfWeek(from: time)) - \(getMonthAndYear(from: time))", color: color)
                }
            }

        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    CategoryRoutineDetailsView(title: "", note: "", selectedDays: "", endingTime: Date())
}
