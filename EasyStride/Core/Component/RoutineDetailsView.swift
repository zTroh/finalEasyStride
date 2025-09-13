//
//  RoutineDetailsView.swift
//  EasyStride
//
//  Created by Zlanny on 12/25/24.
//

import SwiftUI

struct RoutineDetailsView: View {
    let title: String
    let note: String?
    let status: CompletionStatus
    let selectedDays: String
    let time: Date?
    let endDate: Date?
    var lineLimit: Bool = false
    var color = Color.white
    var body: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
            // Routine Title with completion status
            VStack(alignment: .leading, spacing: 0){
                ActivityMainTextView(title: title, color: color)
                    .lineLimit(nil)
                if let notes = note, !notes.isEmpty {
                    SmallImageView(iconName: AppConstants.IconNames.textAppend, color: color)
                }
            }
            
            VStack(alignment: .leading, spacing: AppConstants.Spacing.small){
                // Selected Days for the routine
                SubTextView(
                    title: "\(selectedDays.count > 1 ? "Days:" : "Day:") \(sortedAndFormattedSelectedDays(selectedDays))",
                    color: color
                )
                if let endDate = endDate {
                    SubTextView(
                        title: "Ending: \(dayOfWeek(from: endDate)) - \(getMonthAndYear(from: endDate))",
                        color: color
                    )
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    RoutineDetailsView(
        title: "Morning Exercise", note: "",                   // Example title
        status: .pending,                            // Example status
        selectedDays: "1,3,5",                       // Example selected days (e.g., Monday, Wednesday, Friday)
        time: Date(), endDate: Date()                                 // Example time (current date/time)
    )
    .background(Color.black)                        // Background to contrast text
}
