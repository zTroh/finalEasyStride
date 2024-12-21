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
/// A view model responsible for managing the state and behavior of the home view in the ActivityCalendar app.
@Observable class HomeViewModel {
    // MARK: - let Properties
    var  accomplishedGoalMessages: String = ""
    var  incompleteGoalMessages: String = ""
    var  partiallyAccomplishedMessages:String = ""
    var selectedReminder: ReminderDataModel?
    var selectedRoutine: RoutineDataModel?
    
    
    
    var headerMessage: String = ""
    init() {
        getUserDefaultMessages()
    }
    private func getUserDefaultMessages() {
         let userDefaults = UserDefaults.standard
         let currentDate = Date()

        if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
            Calendar.current.isDate(lastSavedDate, inSameDayAs: currentDate) {
            accomplishedGoalMessages =  userDefaults.string(forKey: AppConstants.UserDefault.AppStorage.accomplishedGoalMessages) ?? AppConstants.AppMessage.accomplishedGoalMessages.randomElement()!
            
            incompleteGoalMessages = userDefaults.string(forKey: AppConstants.UserDefault.AppStorage.incompleteGoalMessages) ?? AppConstants.AppMessage.incompleteGoalMessages.randomElement()!
            
            partiallyAccomplishedMessages = userDefaults.string(forKey: AppConstants.UserDefault.AppStorage.partiallyAccomplishedMessages) ?? AppConstants.AppMessage.partiallyAccomplishedMessages.randomElement()!
        
            headerMessage = userDefaults.string(forKey: AppConstants.UserDefault.AppStorage.headerMessage) ?? AppConstants.AppMessage.headerMessage.randomElement()!
            
         } else {
             accomplishedGoalMessages =  AppConstants.AppMessage.accomplishedGoalMessages.randomElement()!
             incompleteGoalMessages = AppConstants.AppMessage.incompleteGoalMessages.randomElement()!
             partiallyAccomplishedMessages = AppConstants.AppMessage.partiallyAccomplishedMessages.randomElement()!
             headerMessage = AppConstants.AppMessage.headerMessage.randomElement()!
             
             userDefaults.set(currentDate, forKey: AppConstants.UserDefault.AppStorage.currentDate)
             userDefaults.set(accomplishedGoalMessages, forKey: AppConstants.UserDefault.AppStorage.accomplishedGoalMessages)
             userDefaults.set(incompleteGoalMessages, forKey: AppConstants.UserDefault.AppStorage.incompleteGoalMessages)
             userDefaults.set(partiallyAccomplishedMessages, forKey: AppConstants.UserDefault.AppStorage.partiallyAccomplishedMessages)
             userDefaults.set(headerMessage, forKey: AppConstants.UserDefault.AppStorage.headerMessage)
         }
     }
    func getHeaderMessage(for status: Status?) -> String {
           switch status {
           case .checked:
               return accomplishedGoalMessages
           case .xmark:
               return incompleteGoalMessages
           case .neutral:
               return  partiallyAccomplishedMessages
           default:
               return headerMessage
           }
       }

    func convert(dayStatus status: Status) -> String {
        switch status {
        case .none: return ""
        case .checked: return AppConstants.IconNames.check
        case .neutral: return AppConstants.IconNames.neutral
        case .xmark: return AppConstants.IconNames.xmark
        }
    }
    // MARK: - Methods
    /// Initializes the current day based on the provided list of days.
    /// - Parameter days: A list of DayModel objects representing days.
    func initializeCurrentDay(days: [EasyStride]) {
//        isDataLoading = true
//        let currentDate = Date()
//        currentDay = days.first(where: { $0.date.formatMonthDayYear() == currentDate.formatMonthDayYear() }) ??
//        EasyStride(date: currentDate, dayOfMonth: Calendar.current.component(.day, from: currentDate), status: nil, dateMarked: currentDate)
//        isDataLoading = false
//        print(".......initializeCurrentDay.....\(currentDay?.status)")
//        print("....initializeCurrentDay\(currentDay)")
    }
}

