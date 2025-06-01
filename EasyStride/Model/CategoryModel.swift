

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
    var isDeletedString: String = DeleteRull.notDeleted.rawValue
    var notes: String? = nil
    var routins: [RoutineDataModel]? = nil
    var activityTask: [ActivityTaskModel]? = nil
    
    /// Computed property for total activity count
    var activityCount: Int {
        let routinsCount = routins?.count ?? 0
        let activityTaskCount = activityTask?.count ?? 0
        return routinsCount + activityTaskCount
    }
    
    init(
        id: UUID = UUID(),
        startDate: Date = Date(),
        icon: String = "",
        name: String = "",
        status: Status? = Status.none,
        colorHex: String = "",
        routins: [RoutineDataModel]? = nil,
        activityTask: [ActivityTaskModel]? = nil,
        notes: String? = nil
    ) {
        self.id = id
        self.startDate = startDate
        self.icon = icon
        self.name = name
        self.status = status
        self.colorHex = colorHex
        self.routins = routins
        self.activityTask = activityTask
        self.notes = notes
    }
}
