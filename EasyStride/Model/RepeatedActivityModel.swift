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
    var status: ReminderStatus
    var title: ActivityEmoji
    var selectedDays: [DayOfWeek]
    var forPredicate:[String]
    var colorHex: String
    var isEmoji: Bool
    var isDeleted: Bool = false// New property added in version 2.
 
    init(id: UUID, date: Date, time: Date? = nil, status: ReminderStatus = .pending, title: ActivityEmoji = ActivityEmoji(id: UUID(), name: "", isSelected: false), selectedDays: [DayOfWeek] = [.sunday], forPredicate: [String] = [""], colorHex: String = "",isEmoji: Bool = false) {
        self.id = id
        self.date = date
        self.time = time
        self.status = status
        self.title = title
        self.selectedDays = selectedDays
        self.forPredicate = forPredicate
        self.colorHex = colorHex
        self.isEmoji = isEmoji
    }

}

enum DayOfWeek: String, CaseIterable, Codable {
    case monday = "Mon"
    case tuesday = "Tue"
    case wednesday = "Wed"
    case thursday = "Thu"
    case friday = "Fri"
    case saturday = "Sat"
    case sunday = "Sun"
    
    // Helper method to get the integer representation of each day
    var realValue: Int {
        switch self  {
        case .sunday: return 1
        case .monday: return 2
        case .tuesday: return 3
        case .wednesday: return 4
        case .thursday: return 5
        case .friday: return 6
        case .saturday: return 7
        }
    }
    
    // Helper method to get the day of week from a Date
    static func currentDayOfWeek(from date: Date = Date()) -> String {
        let calendar = Calendar.current
        let weekdayIndex = calendar.component(.weekday, from: date)
        switch weekdayIndex {
        case 1: return DayOfWeek.sunday.rawValue
        case 2: return DayOfWeek.monday.rawValue
        case 3: return DayOfWeek.tuesday.rawValue
        case 4: return DayOfWeek.wednesday.rawValue
        case 5: return DayOfWeek.thursday.rawValue
        case 6: return DayOfWeek.friday.rawValue
        case 7: return DayOfWeek.saturday.rawValue
        default: return DayOfWeek.monday.rawValue // Default case
        }
    }
}
