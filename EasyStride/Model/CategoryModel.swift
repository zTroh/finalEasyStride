

import SwiftUI
import SwiftData

// MARK: - Day Entity Model
// Representation of a day with unique identifier and status.
@Model
class CategoryModel: Identifiable {
    @Attribute(.unique) var id: UUID = UUID()
    var startDate: Date = Date()
    var item: Int = 0
    var image: String = ""
    var name: String = ""
    var colorHex: String = ""
    var isDeleted: Bool = false
    var notes: String? = ""
    @Relationship(deleteRule: .nullify) var routins: [RoutineDataModel]? = nil
    @Relationship(deleteRule: .nullify) var reminders: [ReminderDataModel]? = nil
    @Relationship(deleteRule: .nullify) var easyStride: [EasyStride]? = nil
    @Relationship(deleteRule: .nullify) var activityTask: [ActivityTask]? = nil
    init(id: UUID = UUID(), startDate: Date = Date(), item: Int = 0, image: String = "",name: String = "",colorHex: String = "", isDeleted: Bool = false, rountines: [RoutineDataModel]? = nil, reminders: [ReminderDataModel]? = nil, easyStride: [EasyStride]? = nil, activityTask: [ActivityTask]? = nil, notes: String? = "") {
        self.id = id
        self.startDate = startDate
        self.item = item
        self.image = image
        self.colorHex = colorHex
        self.isDeleted = isDeleted
        self.name = name
        self.routins = routins
        self.reminders = reminders
        self.easyStride = easyStride
        self.activityTask = activityTask
        self.notes = notes
    }
}

