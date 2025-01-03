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
    var activities: ActivityEmoji
    var status: CompletionStatus
    var colorHex: String
    var isEmoji: Bool
    var isDeleted: Bool = false // New property added in version 2.
 
    init(id: UUID, date: Date, time: Date? = nil, activities: ActivityEmoji = ActivityEmoji(id: UUID(), name: "", isSelected: false, colorHex: ""), status: CompletionStatus = .pending, colorHex: String = "",isEmoji: Bool = false) {
        self.id = id
        self.date = date
        self.time = time
        self.activities = activities
        self.status = status
        self.colorHex = colorHex
        self.isEmoji = isEmoji
    }
}

enum CompletionStatus: String, CaseIterable,Codable {
    case complete = "complete"
    case pending =  "pending"
    case xmardown = "xmardown"
}
