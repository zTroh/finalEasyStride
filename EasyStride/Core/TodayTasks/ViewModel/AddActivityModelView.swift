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
	let maxCounterLimit = 10 // Allow up to 10 characters per input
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
	var counter: Int? = 0
	var counterName: String?
    var editRoutineID: UUID?
    var editReminderID: UUID?
    var editActivityID: UUID?
    var redoActivity: ActivityTaskModel?
    var redoActivityCopy: ActivityTaskModel?
    var redoActivityIndex: Int?
    var redoRoutine: RoutineDataModel?
    var redoDeleteCategory: CategoryModel?
    var redoEditActivity: ActivityTaskModel?
    var redoEditActivityIndex: Int?
    var redoEditRoutine: RoutineDataModel?
    
    var viewState: TodayTasksViewState = .idle
    var timer:Timer?
    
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
		case .counterLimit:
                if var name = counterName, name.count > prefix {
                    name = String(name.prefix(prefix))
                    self.counterName = name
                }
        }


    }
    
    /// Displays the redo button for 5 seconds before automatically dismissing it.
    func showRedoButtonWithTimer() {
        viewState = .showRedoButton
        
        // Cancel any existing timer before starting a new one
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 5, repeats: false) { _ in
            withAnimation {
                self.dismissRedoButton()
            }
        }
    }
    /// Dismisses the redo button and clears redo-related state.
    func dismissRedoButton() {
        viewState = .idle
        timer?.invalidate()
        redoActivity = nil
        redoActivityIndex = nil
    }
    
    func assignSelectedActivity(_ activity: ActivityTaskModel) {
        let filterCategoris = activity.category?.filter { $0.isDeletedString == DeleteRull.notDeleted.rawValue } ?? []
        isEditing = true
        // Assign basic fields from the selected activity.
        activityString = activity.activityText
        color = Color(hex: activity.colorHex) ?? .gray
        selectedTime = activity.startTime
        editActivityID = activity.id
        taskType = activity.taskType ?? .today
        notes = activity.notes ?? ""
        allSeletedCategories = filterCategoris
		counter = activity.counter ?? nil
    }
    
    
    
}
