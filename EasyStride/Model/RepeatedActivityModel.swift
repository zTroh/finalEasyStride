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
    var text: String
    var selectedDays: String
    var colorHex: String
    var isEmoji: Bool
    var isDeleted: Bool
    @Relationship(deleteRule: .nullify, inverse: \CategoryModel.routins)  var category: CategoryModel?
 
    init(id: UUID, date: Date, time: Date? = nil, status: CompletionStatus = .pending, title: String = "", selectedDays: String = "1", colorHex: String = "",isEmoji: Bool = false, isDeleted: Bool = false, category: CategoryModel? = nil) {
        self.id = id
        self.date = date
        self.time = time
        self.status = status
        self.text = title
        self.selectedDays = selectedDays
        self.colorHex = colorHex
        self.isEmoji = isEmoji
        self.isDeleted = isDeleted
        self.category = category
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
        case .sunday: return "sun"
        case .monday: return "mon"
        case .tuesday: return "tue"
        case .wednesday: return "wed"
        case .thursday: return "thu"
        case .friday: return "fri"
        case .saturday: return "sat"
        }
    }
    
    var id: Int { rawValue }

}
extension DayOfWeek {
    /// Converts an array of string representations of day values to an array of `DayOfWeek` enums.
    static func from(strings: String) -> [DayOfWeek] {
         return strings
             .split(separator: ",")
             .compactMap { part in
                 if let intValue = Int(part), let day = DayOfWeek(rawValue: intValue) {
                     return day
                 }
                 return nil
             }
     }
     
}
