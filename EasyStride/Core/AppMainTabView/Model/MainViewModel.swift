//
//  MainModel.swift
//  EasyStride
//
//  Created by Zlanny on 12/26/24.
//

import SwiftUI
import CoreData
import Observation
import Lottie

@Observable
class MainViewModel {
    var numberOfActivity: Int = 0
    var complatedActivity: Int = 0
    var playConfitte:LottiePlaybackMode = .paused
    /// Stores the header message displayed in the home view.
    var headerMessage: String = ""
    /// Stores a message for when goals are accomplished.
    var accomplishedGoalMessages: String = ""
    /// Stores a message for when goals are incomplete.
    var incompleteGoalMessages: String = ""
    /// Stores a message for when goals are partially accomplished.
    var partiallyAccomplishedMessages: String = ""
    var dayStatus: EasyStride?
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
            complatedActivity = userDefaults.integer(forKey: AppConstants.UserDefault.AppStorage.complatedActivity)
            numberOfActivity = userDefaults.integer(forKey: AppConstants.UserDefault.AppStorage.numberOfActivity)
            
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
            userDefaults.set(currentDate, forKey: AppConstants.UserDefault.AppStorage.currentActivities)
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
    
    
    func saveNumberOfActivity() {
        let userDefaults = UserDefaults.standard
        print(numberOfActivity)
        userDefaults.set(numberOfActivity, forKey: AppConstants.UserDefault.AppStorage.numberOfActivity)
    }
    func saveComplatedActivity() {
        let userDefaults = UserDefaults.standard
        print("\(complatedActivity)")
        userDefaults.set(complatedActivity, forKey: AppConstants.UserDefault.AppStorage.complatedActivity)
    }
    
    func incrementNumberOfActivity() {
        numberOfActivity += 1
    }
    func incrementComplatedActivity() {
        complatedActivity += 1
    }
    func decrementNumberOfActivity() {
        numberOfActivity -= 1
    }
    func decrementComplatedActivity() {
        complatedActivity -= 1
    }
    
    func isActivitiesCompleted() -> Bool {
        numberOfActivity == complatedActivity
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
}

