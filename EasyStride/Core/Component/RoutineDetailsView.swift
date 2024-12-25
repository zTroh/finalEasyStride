//
//  RoutineDetailsView.swift
//  EasyStride
//
//  Created by Zlanny on 12/25/24.
//

import SwiftUI

struct RoutineDetailsView: View {
    let title: String
    let status: CompletionStatus
    let selectedDays: String
    let time: Date?

    var body: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
            // Routine Title with completion status
            MainTextView(title: title, color: .white)
                .lineLimit(2)
                .strikethrough(status == .complete) // Strikethrough if completed
                .padding(.bottom, AppConstants.Spacing.small)

            // Selected Days for the routine
            SubTextView(
                title: formatSelectedDays(selectedDays.split(separator: ",").map { String($0) }),
                color: .white
            )

            // Routine Time
            SubTextView(title: getTime(from: time ?? Date()), color: .white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    RoutineDetailsView(
        title: "Morning Exercise",                   // Example title
        status: .pending,                            // Example status
        selectedDays: "1,3,5",                       // Example selected days (e.g., Monday, Wednesday, Friday)
        time: Date()                                 // Example time (current date/time)
    )
    .background(Color.black)                        // Background to contrast text
    .previewLayout(.sizeThatFits)                   // Adjust preview layout
}
