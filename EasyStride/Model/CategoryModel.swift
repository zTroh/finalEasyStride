

import SwiftUI
import SwiftData

// MARK: - Day Entity Model
// Representation of a day with unique identifier and status.
@Model
class CategoryModel: Identifiable {
    @Attribute(.unique) var id: UUID = UUID()
    var startDate: Date = Date()
    var icon: String = ""
    var name: String = ""
    var status: Status? = Status.none
    var colorHex: String = ""
    var isDeleted: Bool = false
    var notes: String? = nil
    @Relationship(deleteRule: .nullify, inverse: \RoutineDataModel.category) var routins: [RoutineDataModel]? = nil
    @Relationship(deleteRule: .nullify, inverse: \ReminderDataModel.category) var reminders: [ReminderDataModel]? = nil
    @Relationship(deleteRule: .nullify, inverse: \ActivityTaskModel.category) var activityTask: [ActivityTaskModel]? = nil

    /// Computed property for total activity count
    var activityCount: Int {
        let routinsCount = routins?.count ?? 0
        let remindersCount = reminders?.count ?? 0
        let activityTaskCount = activityTask?.count ?? 0
        return routinsCount + remindersCount + activityTaskCount
    }

    init(
        id: UUID = UUID(),
        startDate: Date = Date(),
        icon: String = "",
        name: String = "",
        status: Status? = Status.none,
        colorHex: String = "",
        isDeleted: Bool = false,
        routins: [RoutineDataModel]? = nil,
        reminders: [ReminderDataModel]? = nil,
        activityTask: [ActivityTaskModel]? = nil,
        notes: String? = nil
    ) {
        self.id = id
        self.startDate = startDate
        self.icon = icon
        self.name = name
        self.status = status
        self.colorHex = colorHex
        self.isDeleted = isDeleted
        self.routins = routins
        self.reminders = reminders
        self.activityTask = activityTask
        self.notes = notes
    }
}
