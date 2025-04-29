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
    var startDate: Date = Date()
    var time: Date? = nil
    var status: CompletionStatus = CompletionStatus.pending
    var statusString: String = ""
    var activityText: String = ""
    var selectedDays: String = ""
    var icon: String = ""
    var colorHex: String = ""
    var isDeleted: Bool = false
    var notes: String? = nil
    var activityTaskModel: [ActivityTaskModel]?
    var category: [CategoryModel]?
    var endDate: Date? = nil
    init(id: UUID, startDate: Date, time: Date? = nil, status: CompletionStatus = .pending,statusString: String , title: String = "", selectedDays: String = "1",icon: String = "", colorHex: String = "", isDeleted: Bool = false,endDate: Date? = nil, category: [CategoryModel]? = nil, notes: String? = nil) {
        self.id = id
        self.startDate = startDate
        self.time = time
        self.status = status
        self.activityText = title
        self.selectedDays = selectedDays
        self.icon = icon 
        self.colorHex = colorHex
        self.isDeleted = isDeleted
        self.endDate = endDate
        self.category = category
        self.notes = notes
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
        case .monday: return "mondays"
        case .tuesday: return "tuesday"
        case .wednesday: return "wednesday"
        case .thursday: return "thurday"
        case .friday: return "friday"
        case .saturday: return "saterday"
        }
    }
    
    // Helper method to get the integer representation of each day
    var shortDayNames: String {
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
