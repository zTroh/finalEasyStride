//
//  CreateReminderViewModel.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/20/24.
//

import SwiftUI
@Observable
class CreateReminderViewModel {
    var title: String = ""
    var emoji: String = "⚽️"
    //    var isDateSelected = false
    var selectedDate: Date = Date() // Holds selected date
    var selectedTime: Date = Date() // Holds selected time
    var selectedStatus:CompletionStatus = .pending
    var selectedDays: Set<DayOfWeek> = [] // Holds
    var isEditing = false
    var editingIndex: Int?
    var editingRoutineIndex: Int?
    var editingCurrentDayActivityIndex: Int?
    var showRedoButton: Bool = false
    var editingReminderIndex: Int?
    var restrictEditingForPastDates: Bool = true // Optionto restrict editing for past activities
    var color: Color = Color.clear
    var showAlert: Bool = false // Controls whether the alert is shown
    var groupingOption: GroupingReminderOption = .completion
    var groupingRoutine: GroupingOption = .time
    var typeOfActivity: ActivityType = .routine
    var editedReminder: ReminderDataModel?
    var editeCurrentDayActivity:  ActivityTaskModel?
    
    var redoTimer: Timer?
    var editedRoutine: RoutineDataModel?
    var routineActivity: [RoutineDataModel] = []
    let maxCharacterLimit = 500 // Allow up to 10 characters per input
    var deleteReminder = false
    var deleteRoutine = false
    var deleteCurrentDayActivity = false
    
    func resetNewReminder() {
        selectedDate = Date()
        selectedTime = Date() // Reset to current time after adding or updating
        selectedStatus = .pending
    }
    // Enforces the text field limits (3 emojis or 10 characters max)
    func enforceTextFieldLimits() {
        // Only allow up to 3 emojis
        let limitedCharacters = String(title.prefix(maxCharacterLimit))
        // Combine emojis and text together, ensuring the limits apply
        title =  limitedCharacters
    }
    
    
    // Hide the Redo button
    func hideRedoButton() {
        showRedoButton = false
        redoTimer?.invalidate()
        redoTimer = nil
    }
    // Show the Redo button for a limited time
    func showRedoButtonForLimitedTime() {
        showRedoButton = true
        redoTimer?.invalidate() // Invalidate any previous timer
        redoTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: false) { [weak self] _ in
            self?.hideRedoButton()
        }
    }
    // Reset the input for new activity
    func resetNewActivity() {
        emoji = ""
        title = ""
        selectedDays = []
        selectedTime = Date()
        color = Color.clear
    }
    
}

// Enum to represent the different ways to section activities
enum GroupingReminderOption {
    case completion
    case date
    case time
}
enum GroupingOption {
    case time
    case daysOfWeek
}

enum ActivityType: String, CaseIterable {
    case remind
    case routine
    case activity
}
