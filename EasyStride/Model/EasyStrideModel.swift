//
//  EasyStrideModel.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/21/24.
//

//
//  DayModel.swift
//  ActivitiyCalendar
//
//  Created by oldManny on 7/19/24.
//

import SwiftUI
import SwiftData

// MARK: - Day Entity Model
// Representation of a day with unique identifier and status.
@Model
class EasyStride: Identifiable {
    var id: UUID
    var date: Date = Date()
    var status: Status? = Status.none
    var dayOfMonth: Int? = nil
    var activities: [ActivityEmoji] = []
    var dateMarked: Date? = nil
    @Relationship(deleteRule: .nullify, inverse: \CategoryModel.easyStride)  var category: [CategoryModel]?
    
    init(date: Date, dayOfMonth: Int?, status: Status?, actitvity: [ActivityEmoji] = [], dateMarked: Date? = nil, category: [CategoryModel]? = nil) {
        self.id = UUID()
        self.date = date
        self.dayOfMonth = dayOfMonth
        self.status = status
        self.activities = actitvity
        self.dateMarked = dateMarked
        self.category = category
    }
    
    // Determine if the date is today.
    var isToday: Bool {
        return Calendar.current.isDateInToday(self.date)
    }
    var isWeekend: Bool {
        let calendar = Calendar.current
        let components = calendar.component(.weekday, from: date)
        return components == 1 || components == 7 // Sunday or Saturday
    }
    var dayOfWeekShort: String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEE"
        return dateFormatter.string(from: date)
    }
}

// Enumeration of potential statuses a day can have.
enum Status: String, CaseIterable,Codable {
    case none = "None"
    case checked = "Checked"
    case xmark = "X Mark"
    case neutral = "Neutral Mark"
    
    // Provide a color associated with each status.
    var color: Color? {
        switch self {
        case .none: return nil
        case .checked: return Color(AppConstants.Colors.checkStatusColor)
        case .xmark: return Color(AppConstants.Colors.xmarkStatusColor)
        case .neutral: return Color(AppConstants.Colors.neutralStatusColor)
        }
    }
    var getStatusIconName: String {
        switch self {
        case .none: return ""
        case .checked:
            return AppConstants.IconNames.check
        case .xmark:
            return AppConstants.IconNames.xmark
        case .neutral:
            return AppConstants.IconNames.neutral
        }
    }

}

struct ActivityEmoji: Identifiable, Hashable, Codable {
    var id: UUID
    var text: String
    var isSelected: Bool
    var colorHex: String
    var startTime: Date?
    var complationTime: Date?
    var daysOfWeek: String?
    var taskType: TaskType?
    var notes: String? = ""
    init(id: UUID, name: String, isSelected: Bool, colorHex: String, startTime: Date? = nil, complationTime: Date? = nil, daysOfWeek: String? = nil, taskType: TaskType? = nil,notes: String? = "") {
        self.id = id
        self.text = name
        self.isSelected = isSelected
        self.colorHex = colorHex
        self.startTime = startTime
        self.complationTime = complationTime
        self.daysOfWeek = daysOfWeek
        self.taskType = taskType
        self.notes = notes
    }
}
@Model
class ActivityTask: Identifiable {
    var id: UUID = UUID()
    var text: String = ""
    var colorHex: String = ""
    var startTime: Date? = nil
    var complationTime: Date? = nil
    var daysOfWeek: String? = nil
    var taskType: TaskType? = nil
    var notes: String? = ""
    @Relationship(deleteRule: .nullify, inverse: \CategoryModel.activityTask)  var category: [CategoryModel]?
    
    init(id: UUID, name: String, colorHex: String, startTime: Date? = nil, complationTime: Date? = nil, daysOfWeek: String? = nil, taskType: TaskType? = nil,notes: String? = "",category: [CategoryModel]?) {
        self.id = id
        self.text = name
        self.colorHex = colorHex
        self.startTime = startTime
        self.complationTime = complationTime
        self.daysOfWeek = daysOfWeek
        self.taskType = taskType
        self.notes = notes
        self.category = category
    }
}
