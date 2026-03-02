//
//  HomeScreenActivityRoutineView.swift
//  EasyStride
//
//  Created by Zlanny on 3/16/25.
//

import SwiftUI

struct HomeScreenActivityRoutineView: View {
    let title: String
    let note: String?
    let status: CompletionStatus
    let selectedDays: String
    let time: Date?
    var lineLimit: Bool = false
    var color = Color.white
    var body: some View {
        VStack(alignment: .leading) {
            // Routine Title with completion status
            VStack(alignment: .leading, spacing: 0){
                ActivityMainTextView(title: title, color: color)
                    .lineLimit(lineLimit ? 2 : nil)
                    .strikethrough(status == .complete) // Strikethrough if completedZ
            }
            .padding(.bottom, AppConstants.Spacing.small)
            
            // Routine Time
            SubTextView(title: getTime(from: time ?? Date()), color: color)
            if let time = time {
                SubTextView(title: "\(status == .complete ? "Completed:" : "Start:") \(getTime(from: time))", color: color)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    HomeScreenActivityRoutineView(
        title: "Morning Exercise", note: "",                   // Example title
        status: .pending,                            // Example status
        selectedDays: "1,3,5",                       // Example selected days (e.g., Monday, Wednesday, Friday)
        time: Date()                                 // Example time (current date/time)
    )
}
