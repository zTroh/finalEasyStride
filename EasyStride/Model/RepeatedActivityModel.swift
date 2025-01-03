//
//  RepeatedActivityModel.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

import Foundation
import SwiftUI
import SwiftData

// MARK: - Day Entity Model
// Representation of a day with unique identifier and status.
@Model
class RoutineDataModel: Identifiable {
    @Attribute(.unique) var id: UUID = UUID()
    var date: Date
    var time: Date?
    var status: CompletionStatus
    var title: ActivityEmoji
    var selectedDays: String
    var colorHex: String
    var isEmoji: Bool
    var isDeleted: Bool = false// New property added in version 2.
 
    init(id: UUID, date: Date, time: Date? = nil, status: CompletionStatus = .pending, title: ActivityEmoji = ActivityEmoji(id: UUID(), name: "", isSelected: false, colorHex: ""), selectedDays: String = "1", colorHex: String = "",isEmoji: Bool = false) {
        self.id = id
        self.date = date
        self.time = time
        self.status = status
        self.title = title
        self.selectedDays = selectedDays
        self.colorHex = colorHex
        self.isEmoji = isEmoji
    }

}

enum DayOfWeek: Int, CaseIterable, Codable, Identifiable {
    case monday = 2
    case tuesday = 3
    case wednesday = 4
    case thursday = 5
    case friday = 6
    case saturday = 7
    case sunday = 1
    
    // Helper method to get the integer representation of each day
    var day: String {
        switch self  {
        case .sunday: return "sunday"
        case .monday: return "monday"
        case .tuesday: return "tuesday"
        case .wednesday: return "wednesday"
        case .thursday: return "thursday"
        case .friday: return "friday"
        case .saturday: return "saturday"
        }
    }
    
    var id: Int { rawValue }

}
extension DayOfWeek {
    static func name(from dayNumber: String) -> String {
        guard let dayInt = Int(dayNumber),
              let day = DayOfWeek(rawValue: dayInt) else {
            return "Unknown"
        }
        return day.day.capitalized
    }
}
