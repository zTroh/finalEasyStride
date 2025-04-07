//
//  RepeatedActivityCellView.swift
//  EasyStride
//
//  Created by [Your Name] on [Date].
//

import SwiftUI

// MARK: - RepeatedActivityCellView
/// A view representing a single repeated activity, displaying the days and the activity title.
struct RepeatedActivityCellView: View {
    // MARK: - Properties
    var repeatedActivityModel: RoutineDataModel // Model representing the repeated activity
    var complete: Bool? // Optional flag indicating if the activity is complete

    var body: some View {
        VStack {
            // MARK: - Selected Days Section
            HStack {
                // Loop through the selected days, convert them into readable day names, and display them as buttons
                ForEach(repeatedActivityModel.selectedDays.split(separator: ",").map { String($0) }, id: \.self) { day in
                    SmallStringButtonView(title: DayOfWeek.dayName(from: day))
                }
            }
            
            // MARK: - Activity Title Section
            MidStringView(title: repeatedActivityModel.activityText)
        }
    }
}

// MARK: - Helper Method for Day Name Conversion
extension DayOfWeek {
    /// Converts a string representing a day index (e.g., "1" for Sunday) to a human-readable name.
    static func dayName(from day: String) -> String {
        guard let dayInt = Int(day), let dayEnum = DayOfWeek(rawValue: dayInt) else {
            return "Unknown" // Return a fallback for invalid day inputs
        }
        return dayEnum.day.capitalized // Convert day enum to a user-friendly name
    }
}

//#Preview {
//    RepeatedActivityCellView(
//        repeatedActivityModel: RoutineDataModel(
//            id: UUID(),
//            date: Date(),
//            status: .pending,
//            title: ActivityEmoji(name: "Yoga"),
//            selectedDays: "1,3,5",
//            colorHex: "#FF5733",
//            isEmoji: false
//        ),
//        complete: false
//    )
//}

