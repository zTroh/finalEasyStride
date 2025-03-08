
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
    let categoryMaxCharacterLimit = 3 // Allow up to 10 characters per input
    var selectedDate: Date = Date() // Holds selected date
    var selectedTime: Date = Date() // Holds selected time
    var selectedDays: Set<DayOfWeek> = [] // Holds
    var endDate: Date? = nil
    var color: Color = Color.green
    var selectedRepeatOption:RecurrenceType = .none
    var isEditing: Bool = false
    var categoryName: String = ""
    var categoryNote: String = ""
    var categoryColor: Color = Color.green
    var categoryImage: String = AppConstants.IconNames.sfSymbols.randomElement() ?? ""
    var allSeletedCategories: [CategoryModel] = []
    var selectedSymbols: Set<String> = []
    var editRoutineID: UUID?
    var editReminderID: UUID?
    var editActivityID: UUID?
    var redoActivity: ActivityTaskModel?
    var redoActivityIndex: Int?
    var redoRoutine: RoutineDataModel?
    var redoReminder: ReminderDataModel?
    var redoDeleteCategory: CategoryModel?
    var redoEditActivity: ActivityTaskModel?
    var redoEditActivityIndex: Int?
    var redoEditRoutine: RoutineDataModel?
    var redoEditReminder: ReminderDataModel?
    
   
    var alertMessage = ""
    func enforceTextFieldLimits(prefix: Int) {
        let limitedCharacters = String(activityString.prefix(prefix))
        activityString =  limitedCharacters
    }
}
enum TaskType:String, CaseIterable,Codable  {
    case reminder
    case routine
    case today
}

