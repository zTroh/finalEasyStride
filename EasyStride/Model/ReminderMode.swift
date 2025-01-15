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
    var isEmoji: Bool = false
    var isDeleted: Bool = false
    var notes: String? = ""
    @Relationship(deleteRule: .nullify, inverse: \CategoryModel.reminders)  var category: CategoryModel?
 
    init(id: UUID, startDate: Date, time: Date? = nil, text: String = "", status: CompletionStatus = .pending,statusString: String = "", colorHex: String = "",isEmoji: Bool = false, isDeleted: Bool = false, category: CategoryModel? = nil, notes: String? = nil) {
        self.id = id
        self.startDate = startDate
        self.time = time
        self.text = text
        self.status = status
        self.statusString = statusString
        self.colorHex = colorHex
        self.isEmoji = isEmoji
        self.isDeleted = isDeleted
        self.category = category
        self.notes = notes
    }
}

enum CompletionStatus: String, CaseIterable,Codable {
    case complete = "complete"
    case pending =  "pending"
    case xmardown = "xmardown"
}
