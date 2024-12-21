//
//  RepeatedActivityViewModel.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/19/24.
//

import SwiftUI
@Observable
class RepeatedActivityViewModel {
    var activities: [RoutineDataModel] = []
       var newActivity: ActivityEmoji?
    var selectedDays: Set<DayOfWeek> = [] // Holds selected days of the week
        var title: String = ""
        var emoji: String = ""
       var selectedTime: Date = Date() // Holds selected time
       var editingIndex: Int?
    var color: Color = Color.clear
    var groupingOption: GroupingOption = .time // Default to grouping by activity
       var showRedoButton: Bool = false
    
       
       var lastDeletedActivity: RoutineDataModel?
       var lastDeletedIndex: Int?
       var lastEditedActivity: RoutineDataModel?
       var lastEditedIndex: Int?
       var redoTimer: Timer?

       // Show the Redo button for a limited time
      func showRedoButtonForLimitedTime() {
           showRedoButton = true
           redoTimer?.invalidate() // Invalidate any previous timer
           redoTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: false) { [weak self] _ in
               self?.hideRedoButton()
           }
       }

       // Hide the Redo button
       func hideRedoButton() {
           showRedoButton = false
           redoTimer?.invalidate()
           redoTimer = nil
       }
    // Reset the input for new activity
    func resetNewActivity() {
        emoji = ""
        title = ""
        selectedDays = []
        selectedTime = Date() // Reset to current time after adding or updating
        lastEditedActivity = nil
    }
}

// Enum to represent the different ways to section activities
