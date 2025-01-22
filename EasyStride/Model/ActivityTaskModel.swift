//
//  ActivityTaskModel.swift
//  EasyStride
//
//  Created by Zlanny on 1/17/25.
//
import SwiftUI
import SwiftData

@Model
class ActivityTaskModel: Identifiable {
    var id: UUID = UUID()
    var text: String = ""
    var colorHex: String = ""
    var startTime: Date = Date()
    var complationTime: Date? = nil
    var daysOfWeek: String? = nil
    var taskType: TaskType? = nil
    var notes: String? = ""
    var isComplete: Bool = false
    var routine: RoutineDataModel? = nil
    var reminder: ReminderDataModel? = nil
    var isDeleted: Bool = false
    @Relationship(deleteRule: .nullify, inverse: \CategoryModel.activityTask)  var category: [CategoryModel]?
    
    init(id: UUID, name: String, colorHex: String, startTime: Date = Date(), complationTime: Date? = nil, daysOfWeek: String? = nil, taskType: TaskType? = nil,notes: String? = "",isComplete: Bool = false,category: [CategoryModel]?) {
        self.id = id
        self.text = name
        self.colorHex = colorHex
        self.startTime = startTime
        self.complationTime = complationTime
        self.daysOfWeek = daysOfWeek
        self.taskType = taskType
        self.notes = notes
        self.isComplete = false
        self.category = category
    }
}
