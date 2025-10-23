//
//  CalendarRoutineDetailView.swift
//  EasyStride
//
//  Created by Zlanny on 4/13/25.
//

import SwiftUI

struct CalendarActivityDetailView: View {
    let title: String
    let note: String?
    let status: CompletionStatus
    let time: Date?
    let dayWeek: Date
    var color = Color.white
    var body: some View {
        VStack(alignment: .leading) {
            // Routine Title with completion status
            VStack(alignment: .leading, spacing: 0){
                ActivityMainTextView(title: title, color: color)
                    .lineLimit(nil)
                if let notes = note, !notes.isEmpty {
                    SmallImageView(iconName: AppConstants.IconNames.textAppend, color: color)
                }
            }
            .padding(.bottom, AppConstants.Spacing.small)
            // Routine Time
            if let time = time {
                SubTextView(title: "\(status == .complete ? "Completed:" : "Starting:") \(dayOfWeek(from: time)) - \(getTime(from: time))", color: color)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

//#Preview {
//    CalendarRoutineDetailView(
//        title: "Morning Exercise", note: "",                   // Example title
//        status: .pending                       // Example selected days (e.g., Monday, Wednesday, Friday)
//        time: Date(), endDate: Date()                                 // Example time (current date/time)
//    )
//    .background(Color.black)                        // Background to contrast text
//}
