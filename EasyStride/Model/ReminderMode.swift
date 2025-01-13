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
    var date: Date
    var time: Date?
    var text: String
    var status: CompletionStatus
    var colorHex: String
    var isEmoji: Bool
    var isDeleted: Bool
    @Relationship(deleteRule: .nullify, inverse: \CategoryModel.reminders)  var category: CategoryModel?
 
    init(id: UUID, date: Date, time: Date? = nil, text: String = "", status: CompletionStatus = .pending, colorHex: String = "",isEmoji: Bool = false, isDeleted: Bool = false, category: CategoryModel? = nil) {
        self.id = id
        self.date = date
        self.time = time
        self.text = text
        self.status = status
        self.colorHex = colorHex
        self.isEmoji = isEmoji
        self.isDeleted = isDeleted
        self.category = category
    }
}

enum CompletionStatus: String, CaseIterable,Codable {
    case complete = "complete"
    case pending =  "pending"
    case xmardown = "xmardown"
}
