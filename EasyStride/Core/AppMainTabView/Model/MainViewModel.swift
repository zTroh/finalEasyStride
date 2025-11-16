//
//  MainModel.swift
//  EasyStride
//
//  Created by Zlanny on 12/26/24.
//

import SwiftUI
import SwiftData
import Lottie

@Observable
class MainViewModel {
    /// Stores the header message displayed in the home view.
    var headerMessage: String = ""
    /// Stores a message for when goals are accomplished.
    var accomplishedGoalMessages: String = ""
    /// Stores a message for when goals are incomplete.
    var incompleteGoalMessages: String = ""
    /// Stores a message for when goals are partially accomplished.
    var partiallyAccomplishedMessages: String = ""
    var dayStatus: EasyStride?
    /// The SwiftData model context injected from the parent view or environment.
    var playConfitte: LottiePlaybackMode = .paused
	var activities: [ActivityTaskModel]?

	var currentActivityWithNoRegular: [ActivityTaskModel] {
		activities?.filter { !$0.regular } ?? []
	}

	init() {
        getUserDefaultMessages()
    }
    /// Triggers the confetti animation based on status
    func playConfettiIfNeeded() {
        guard let status = dayStatus?.status else { return }
        if (status == .checked || status == .neutral) && (activities?.isEmpty ?? false) {
            triggerVibration(for: .success)
            playConfitte = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))
        }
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

	func isAllActivitiesCompleted(removeComplatedActivities: Bool) -> Bool {
		guard removeComplatedActivities, let activities = activities, !activities.isEmpty else {
			return false
		}
		return activities.allSatisfy { $0.isCompleteString == true }
	}

	var filterForCompletedActivities: [ActivityTaskModel] {
	    activities?.filter { $0.isCompleteString } ?? []
	}
	var filterForIncomplatedActivitied: [ActivityTaskModel] {
	    activities?.filter { !$0.isCompleteString } ?? []
	}

	func fetchCurrentDayActivity(modelContext: ModelContext) {

			let currentActivity = FetchDescriptor<ActivityTaskModel>( predicate: ActivityTaskModel.allCurrentActivityiesWithSpontaneous())

			do {
				
				let items = try modelContext.fetch(currentActivity)
				let result = try modelContext.fetch(FetchDescriptor<EasyStride>(predicate: EasyStride.currentPredicate()))

                    dayStatus = result.first
                    activities = items

			} catch {
				print("❌ Failed to delete EasyStride records: \(error.localizedDescription)")
			}
	}

	/// Resets spontaneous activities to pending.
	 func resetActivitiesStatus() {
		currentActivityWithNoRegular.forEach {
			$0.isComplete = .pending
			$0.complationTime = nil
			$0.isCompleteString = false
			$0.counterAmount = 0
		}
	}
	/// Updates all spontaneous activities to the selected status.
	 func updateTasks(with status: Status) {
		 currentActivityWithNoRegular.forEach {
			switch status {
			case .checked:
				$0.isComplete = .complete
				$0.complationTime = Date()
				$0.isCompleteString = true
				$0.counterAmount = $0.counter
			case .xmark:
				$0.isComplete = .xmardown
				$0.complationTime = nil
				$0.isCompleteString = false
				$0.counterAmount = 0
			default:
				break
			}
		}
	}

	/// Sets current day's status to `.none`.
	 func clearStatus() {
		dayStatus?.status = Status.none
		dayStatus?.stateString = Status.none.rawValue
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

