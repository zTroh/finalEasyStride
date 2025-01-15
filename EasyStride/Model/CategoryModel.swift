

import SwiftUI
import SwiftData

// MARK: - Day Entity Model
// Representation of a day with unique identifier and status.
@Model
class CategoryModel: Identifiable {
    @Attribute(.unique) var id: UUID = UUID()
    var date: Date
    var item: Int
    var image: String
    var name: String
    var colorHex: String
    var isDeleted: Bool
    @Relationship(deleteRule: .nullify) var routins: [RoutineDataModel]?
    @Relationship(deleteRule: .nullify) var reminders: [ReminderDataModel]?
    @Relationship(deleteRule: .nullify) var EasyStride: [EasyStride]?
    init(id: UUID = UUID(), date: Date = Date(), item: Int = 0, image: String = "",name: String = "",colorHex: String = "", isDeleted: Bool = false, rountines: [RoutineDataModel]? = nil, reminders: [ReminderDataModel]? = nil, EasyStride: [EasyStride]? = nil) {
        self.id = id
        self.date = date
        self.item = item
        self.image = image
        self.colorHex = colorHex
        self.isDeleted = isDeleted
        self.name = name
        self.routins = routins
        self.reminders = reminders
        self.EasyStride = EasyStride
    }
}

