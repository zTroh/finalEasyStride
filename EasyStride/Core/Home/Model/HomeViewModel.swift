//
//  HomeViewModel.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

import SwiftUI
import CoreData
import Observation

// MARK: - HomeViewModel
/// A view model responsible for managing the state and behavior of the home view in the EasyStride app.
@Observable class HomeViewModel {
    // MARK: - Properties
    /// Stores a message for when goals are accomplished.
    var accomplishedGoalMessages: String = ""
    /// Stores a message for when goals are incomplete.
    var incompleteGoalMessages: String = ""
    /// Stores a message for when goals are partially accomplished.
    var partiallyAccomplishedMessages: String = ""
    /// Stores the currently selected reminder (if any).
    var selectedReminder: ReminderDataModel?
    /// Stores the currently selected routine (if any).
    var selectedRoutine: RoutineDataModel?
    /// Stores the header message displayed in the home view.
    var headerMessage: String = ""

    // MARK: - Initializer
    /// Initializes the view model and fetches user default messages.
    init() {
        getUserDefaultMessages()
    }

    // MARK: - Fetch User Default Messages
    /// Fetches or generates default messages for the current date.
    private func getUserDefaultMessages() {
        let userDefaults = UserDefaults.standard
        let currentDate = Date()
        
        // Check if there are saved messages for the current date in UserDefaults.
        if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
           Calendar.current.isDate(lastSavedDate, inSameDayAs: currentDate) {
            
            // Retrieve saved messages from UserDefaults or fallback to random default messages.
            accomplishedGoalMessages = userDefaults.string(forKey: AppConstants.UserDefault.AppStorage.accomplishedGoalMessages) ?? AppConstants.AppMessage.accomplishedGoalMessages.randomElement()!
            incompleteGoalMessages = userDefaults.string(forKey: AppConstants.UserDefault.AppStorage.incompleteGoalMessages) ?? AppConstants.AppMessage.incompleteGoalMessages.randomElement()!
            partiallyAccomplishedMessages = userDefaults.string(forKey: AppConstants.UserDefault.AppStorage.partiallyAccomplishedMessages) ?? AppConstants.AppMessage.partiallyAccomplishedMessages.randomElement()!
            headerMessage = userDefaults.string(forKey: AppConstants.UserDefault.AppStorage.headerMessage) ?? AppConstants.AppMessage.headerMessage.randomElement()!
            
        } else {
            // If no messages exist for today, generate random default messages.
            accomplishedGoalMessages = AppConstants.AppMessage.accomplishedGoalMessages.randomElement()!
            incompleteGoalMessages = AppConstants.AppMessage.incompleteGoalMessages.randomElement()!
            partiallyAccomplishedMessages = AppConstants.AppMessage.partiallyAccomplishedMessages.randomElement()!
            headerMessage = AppConstants.AppMessage.headerMessage.randomElement()!
            
            // Save the generated messages in UserDefaults.
            userDefaults.set(currentDate, forKey: AppConstants.UserDefault.AppStorage.currentDate)
            userDefaults.set(accomplishedGoalMessages, forKey: AppConstants.UserDefault.AppStorage.accomplishedGoalMessages)
            userDefaults.set(incompleteGoalMessages, forKey: AppConstants.UserDefault.AppStorage.incompleteGoalMessages)
            userDefaults.set(partiallyAccomplishedMessages, forKey: AppConstants.UserDefault.AppStorage.partiallyAccomplishedMessages)
            userDefaults.set(headerMessage, forKey: AppConstants.UserDefault.AppStorage.headerMessage)
        }
    }

    // MARK: - Generate Header Message
    /// Returns an appropriate header message based on the status provided.
    /// - Parameter status: The current status of the day (e.g., checked, xmark, or neutral).
    /// - Returns: A string message corresponding to the given status.
    func getHeaderMessage(for status: Status?) -> String {
        switch status {
        case .checked:
            return accomplishedGoalMessages
        case .xmark:
            return incompleteGoalMessages
        case .neutral:
            return partiallyAccomplishedMessages
        default:
            return headerMessage
        }
    }

    // MARK: - Convert Day Status to Icon Name
    /// Converts a day status into the corresponding icon name.
    /// - Parameter status: The status to convert (e.g., checked, xmark, or neutral).
    /// - Returns: A string representing the name of the corresponding icon.
    func convert(dayStatus status: Status) -> String {
        switch status {
        case .none: return ""
        case .checked: return AppConstants.IconNames.check
        case .neutral: return AppConstants.IconNames.neutral
        case .xmark: return AppConstants.IconNames.xmark
        }
    }

    // MARK: - Reset Selections
    /// Resets the selected reminder and routine to nil.
    func resetSelection() {
        selectedReminder = nil
        selectedRoutine = nil
    }
}
