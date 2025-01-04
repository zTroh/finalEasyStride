
import SwiftUI
@Observable
class AddActivityModelView {
    // MARK: - Published Properties
    var taskType: TaskType = .reminder
    var activityString: String = "" // Stores the text input from the emoji keyboard.
    // Limits for characters (screens) and emojis
    var selectedEmoji:String = "⚽️"
    let maxCharacterLimit = 500 // Allow up to 10 characters per input
    
}
enum TaskType:String, CaseIterable,Codable  {
    case reminder
    case routine
    case today
}
