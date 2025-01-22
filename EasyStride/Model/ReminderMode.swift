//
//  ReminderMode.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

import SwiftUI
import SwiftData

@Model
class ReminderDataModel: Identifiable {
    @Attribute(.unique) var id: UUID = UUID()
    var startDate: Date = Date()
    var time: Date? = nil
    var text: String = ""
    var status: CompletionStatus = CompletionStatus.pending
    var statusString: String = ""
    var colorHex: String = ""
    var icon: String = ""
    var isDeleted: Bool = false
    var notes: String? = nil
    var recurrence: RecurrenceType = RecurrenceType.none
    var recurrenceDays: String = "" // Comma-separated list of days for weekly recurrence (e.g., "1,2,3" for Sun, Mon, Tue)
    @Relationship(deleteRule: .nullify, inverse: \CategoryModel.reminders)  var category: [CategoryModel]?
 
    init(id: UUID, startDate: Date, time: Date? = nil, text: String = "", status: CompletionStatus = .pending,statusString: String = "", colorHex: String = "",icon: String = "", isDeleted: Bool = false, category: [CategoryModel]? = nil, notes: String? = nil,recurrence: RecurrenceType = RecurrenceType.none,  recurrenceDays: String = "" ) {
        self.id = id
        self.startDate = startDate
        self.time = time
        self.text = text
        self.status = status
        self.statusString = statusString
        self.colorHex = colorHex
        self.icon = icon
        self.isDeleted = isDeleted
        self.category = category
        self.notes = notes
        self.recurrence = recurrence
        self.recurrenceDays = recurrenceDays
    }
}

enum CompletionStatus: String, CaseIterable,Codable {
    case complete = "complete"
    case pending =  "pending"
    case xmardown = "xmardown"
}

enum RecurrenceType: String,CaseIterable, Codable {
    case none = "None"
    case weekly = "Weekly"
    case monthly = "Monthly"
    case yearly = "Yearly"
}
