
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
    var selectedDate: Date = Date() // Holds selected date
    var selectedTime: Date = Date() // Holds selected time
    var selectedDays: Set<DayOfWeek> = [] // Holds
    var endDate: Date? = nil
    var color: Color = Color.green
    var selectedRepeatOption: String = "Never" 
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
    
    var redoEditActivity: ActivityTaskModel?
    var redoEditActivityIndex: Int?
    var redoEditRoutine: RoutineDataModel?
    var redoEditReminder: ReminderDataModel?
    // Available repeat options
    var repeatOptions = ["Never", "Daily", "Weekly", "Monthly", "Yearly"]
    
   
    var alertMessage = ""
    // Enforces the text field limits (3 emojis or 10 characters max)
    func enforceTextFieldLimits() {
        // Only allow up to 3 emojis
        let limitedCharacters = String(activityString.prefix(maxCharacterLimit))
        // Combine emojis and text together, ensuring the limits apply
        activityString =  limitedCharacters
    }
}
enum TaskType:String, CaseIterable,Codable  {
    case reminder
    case routine
    case today
}

