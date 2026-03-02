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
    var activityText: String = ""
    var colorHex: String = ""
    var startDate: Date = Date()
    var startTime: Date = Date()
    var complationTime: Date? = nil
    var endDate: Date? = nil
    var daysOfWeek: String? = nil
    var taskType: TaskType? = nil
    var notes: String? = ""
	var counter: Int? = nil
	var counterAmount: Int? = nil
	var counterName: String? = ""
    var isComplete: CompletionStatus = CompletionStatus.pending
    var isCompleteString: Bool = false
    var regular: Bool = false
    @Relationship(deleteRule: .nullify, inverse: \CategoryModel.activityTask) var category: [CategoryModel]? = nil
    @Relationship(deleteRule: .nullify, inverse: \RoutineDataModel.activityTaskModel) var routine: RoutineDataModel? = nil
    var isReminder: Bool = false
    var isDeleted: Bool = false
    var isDeletedString: String = DeleteRull.notDeleted.rawValue
    
    init(id: UUID, name: String, colorHex: String,startDate: Date = Date(), startTime: Date = Date(), complationTime: Date? = nil, daysOfWeek: String? = nil, taskType: TaskType? = nil,notes: String? = "",counter: Int? = nil,counterAmount: Int? = nil,counterName: String? = "",isComplete: CompletionStatus = .pending,isCompleteString: Bool = false, regular: Bool = false,endDate: Date? = nil, category: [CategoryModel]?, isReminder: Bool = false) {
        self.id = id
        self.activityText = name
        self.colorHex = colorHex
        self.startDate = startDate
        self.startTime = startTime
        self.complationTime = complationTime
        self.daysOfWeek = daysOfWeek
        self.taskType = taskType
        self.notes = notes
		self.counter = counter
		self.counterAmount = counterAmount
		self.counterName = counterName
        self.isComplete = isComplete
        self.endDate = endDate
        self.category = category
        self.isCompleteString = isCompleteString
        self.regular = regular
        self.isReminder = isReminder
    }
}

extension ActivityTaskModel {
    /// Sorts the `selectedDays` string in ascending order (e.g., "3,1,2" -> "1,2,3").
    func sortSelectedDays() {
        let sortedDays = daysOfWeek?
            .split(separator: ",") // Split into array of strings
            .compactMap { Int($0) } // Convert to integers
            .sorted() // Sort in ascending order
            .map { String($0) } // Convert back to strings
            .joined(separator: ",") // Join back into a string
        
        daysOfWeek = sortedDays
    }
}
