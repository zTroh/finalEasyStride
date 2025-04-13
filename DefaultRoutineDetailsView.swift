//
//  DefaultRoutineDetailsView.swift
//  EasyStride
//
//  Created by Zlanny on 4/19/25.
//

import SwiftUI

struct DefaultRoutineDetailsView: View {
    let title: String
    let note: String?
    let selectedDays: String
    let time: Date?
    let selectedDate: Date
    let endDate: Date?
    var color = Color.white
    var body: some View {
        VStack(alignment: .leading) {
            // Routine Title with completion status
            VStack(alignment: .leading, spacing: 0){
                MainTextView(title: title, color: color)
                    .lineLimit(nil)
                if let notes = note, !notes.isEmpty {
                    SmallImageView(iconName: AppConstants.IconNames.textAppend, color: color)
                }
            }
            .padding(.bottom, AppConstants.Spacing.small)
            // Routine Time
            if let time = time {
                SubTextView(title: "Start Time: \(dayOfWeek(from: selectedDate)) - \(getTime(from: time))", color: color)
            }
            
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

//#Preview {
//    DefaultRoutineDetailsView()
//}
