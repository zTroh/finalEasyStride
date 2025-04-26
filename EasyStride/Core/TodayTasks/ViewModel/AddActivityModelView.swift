
import SwiftUI
@Observable
class AddActivityModelView {
    // MARK: - Published Properties
    var taskType: TaskType = .today
//    var editCurrentActivity: Bool?
    var activityString: String = "" // Stores the text input from the emoji keyboard.
    var notes: String = ""
    // Limits for characters (screens) and emojis
    var selectedEmoji:String = "⚽️"
    let maxCharacterLimit = 500 // Allow up to 10 characters per input
    let categoryMaxCharacterLimit = 40 // Allow up to 10 characters per input
    var selectedDate: Date = Date() // Holds selected date
    var selectedTime: Date = Date() // Holds selected time
    var selectedDays: Set<DayOfWeek> = [] // Holds
    var endDate: Date = Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date()
    var color: Color = Color.green
    var isEditing: Bool = false
    var categoryName: String = ""
    var categoryNote: String = ""
    var categoryColor: Color = Color.green
    var categoryImage: String = AppConstants.IconNames.sfSymbols.randomElement() ?? ""
    var allSeletedCategories: [CategoryModel] = []
    var editCategorie: CategoryModel?
    var selectedSymbols: Set<String> = []
    var editRoutineID: UUID?
    var editReminderID: UUID?
    var editActivityID: UUID?
    var redoActivity: ActivityTaskModel?
    var redoActivityCopy: ActivityTaskModel?
    var redoActivityIndex: Int?
    var redoRoutine: RoutineDataModel?
    var redoReminder: ReminderDataModel?
    var redoDeleteCategory: CategoryModel?
    var redoEditActivity: ActivityTaskModel?
    var redoEditActivityIndex: Int?
    var redoEditRoutine: RoutineDataModel?
    var redoEditReminder: ReminderDataModel?
    
   
    var alertMessage = ""
    /// Ensures that text fields adhere to their respective character limits.
    func enforceTextFieldLimits(prefix: Int, textField: InputTypeLimits) {
        switch textField {
        case .activityStringLimit:
            if activityString.count > prefix {
                activityString = String(activityString.prefix(prefix))
            }
        case .categoryNameLimit:
            if categoryName.count > prefix {
                categoryName = String(categoryName.prefix(prefix))
            }
        case .categoryNoteLimit:
            if categoryNote.count > prefix {
                categoryNote = String(categoryNote.prefix(prefix))
            }
        case .notesLimit:
            if notes.count > prefix {
                notes = String(notes.prefix(prefix))
            }
        }
    }

}
enum TaskType:String, CaseIterable,Codable  {
    case reminder
    case routine
    case today
}

enum InputTypeLimits: String, CaseIterable {
    case activityStringLimit
    case categoryNameLimit
    case categoryNoteLimit
    case notesLimit
}
