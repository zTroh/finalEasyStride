//
//  EasyStrideModel.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/21/24.
//

import SwiftUI
import SwiftData

// MARK: - Day Entity Model
// Representation of a day with unique identifier and status.
@Model
class EasyStride: Identifiable {
    var id: UUID = UUID()
    var date: Date = Date()
    var status: Status? = Status.none
    var dayOfMonth: Int? = nil
    var dateMarked: Date? = nil
    var stateString: String? = "None"
	var categoryUUIDString: UUID? = nil
    init(date: Date, dayOfMonth: Int?, status: Status?, dateMarked: Date? = nil, stateString: String? = "None") {
        self.id = UUID()
        self.date = date
        self.dayOfMonth = dayOfMonth
        self.status = status
        self.dateMarked = dateMarked
        self.stateString = stateString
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
            case .none: return AppConstants.IconNames.bell
        case .checked:
            return AppConstants.IconNames.check
        case .xmark:
            return AppConstants.IconNames.xmark
        case .neutral:
            return AppConstants.IconNames.neutral
        }
    }
    
}
