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
    var liveActivitySize: Int = 0
    var liveComplatedActivitySize: Int = 0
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
            
            liveActivitySize = userDefaults.integer(forKey: AppConstants.UserDefault.AppStorage.liveActivitySize)
            liveComplatedActivitySize = userDefaults.integer(forKey: AppConstants.UserDefault.AppStorage.liveComplatedActivitySize)
            saveLiveComplatedActivitySize()
            saveLiveActivitySize()
            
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
    
    
    func saveLiveActivitySize() {
        let userDefaults = UserDefaults.standard
        userDefaults.set(liveActivitySize, forKey: AppConstants.UserDefault.AppStorage.liveActivitySize)
    }
    func saveLiveComplatedActivitySize() {
        let userDefaults = UserDefaults.standard
        userDefaults.set(liveComplatedActivitySize, forKey: AppConstants.UserDefault.AppStorage.liveComplatedActivitySize)
    }
    
    func incrementLiveActivitySize() {
        liveActivitySize += 1
    }
    func incrementLiveComplatedActivitySize() {
        liveComplatedActivitySize += 1
    }
    func incrementLiveComplatedActivitySize(by value: Int) {
        liveComplatedActivitySize = value
    }
    
    func decrementLiveActivitySize() {
        liveActivitySize -= 1
    }
    func decrementLiveComplatedActivitySize() {
        liveComplatedActivitySize -= 1
    }
    
    func isActivitiesCompleted() -> Bool {
        liveActivitySize == liveComplatedActivitySize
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

