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
        VStack(alignment: .leading) {
            // Routine Title with completion status
            VStack(alignment: .leading, spacing: 0){
            MainTextView(title: title, color: color)
                .lineLimit(nil)
                .strikethrough(status == .complete) // Strikethrough if completed
                if let notes = note, !notes.isEmpty {
                    SmallImageView(iconName: AppConstants.IconNames.textAppend, color: color)
                }
            
        }
                .padding(.bottom, AppConstants.Spacing.small)

            VStack(alignment: .leading, spacing: AppConstants.Spacing.small){
                // Selected Days for the routine
                SubTextView(
                    title: sortedAndFormattedSelectedDays(selectedDays),
                    color: color
                )

                // Routine Time
                if let time = time {
                    SubTextView(title: "\(status == .complete ? "Complated:" : "Start:") \(getTime(from: time))", color: color)
                }
                if let endDate = endDate {
                    SubTextView(
                        title: "Ending: \(getMonthAndYear(from: endDate))",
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
