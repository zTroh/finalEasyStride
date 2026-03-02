//
//  TaskEnums.swift
//  EasyStride
//
//  Created by Zlanny on 5/31/25.
//

import SwiftUI

enum TaskType:String, CaseIterable,Codable  {
    case reminder
    case routine
    case today
}

enum WeekStart: String, CaseIterable {
    case sunday = "Sunday"
    case monday = "Monday"
}
enum InputTypeLimits: String, CaseIterable {
    case activityStringLimit
    case categoryNameLimit
    case categoryNoteLimit
    case notesLimit
	case counterLimit
}
// MARK: - NavigationPage Enum
/// Enum representing navigation options for the view.
enum CalendarNavigationPage: String, CaseIterable , Identifiable, Hashable {
    case week = "week"  // Navigation to the "week" view.
    case month = "month" // Navigation to the "month" view.
    var id: String { rawValue }
}
enum DeleteRull: String, Codable {
    case isDeleted = "isDeleted"
    case notDeleted = "notDeleted"
    
}
enum CompletionStatus: String, CaseIterable,Codable {
    case complete = "complete"
    case pending =  "pending"
    case xmardown = "xmardown"
}

enum ActivityViewState {
    case loading, loaded, empty
}

// MARK: - Navigation Routes
enum TaskFlowRoute: Hashable {
    case selectCategory
    case createNewCategory
}

enum TodayTasksViewState {
    case idle
    case showAlert
    case showRequiredText
    case showRoutineRequiredText
    case showRedoButton
}
