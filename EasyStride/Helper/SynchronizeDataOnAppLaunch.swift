//
//  SynchronizeDataOnAppLaunch.swift
//  EasyStride
//
//  Created by Zlanny on 1/21/25.
//

import SwiftUI
import SwiftData
import UserNotifications


@Observable
class SynchronizeDataOnAppLaunch {
    var easyStrides: EasyStride?
    
    // MARK: - Fetch Activity Tasks for Today
    @MainActor
     func fetchEasyStrideModelForToday(modelContext: ModelContext) async  {
        do {
            let result = try modelContext.fetch(FetchDescriptor<EasyStride>(predicate: EasyStride.currentPredicate()))
            easyStrides = result.first
        } catch {
            
        }
    }
}

// Usage in your scheduling function
func scheduleNotification(for activity: ActivityTaskModel, title: TaskType) {
    // Assuming activity.startDate contains the date and activity.startTime contains the time
    guard let targetDate = Calendar.current.combine(date: activity.startDate, with: activity.startTime) else {
        print("Error combining date and time")
        return
    }

    let content = UNMutableNotificationContent()
    content.title = title.rawValue.uppercased()
    content.body = "\(activity.activityText)!"
    content.sound = .default

    let triggerDate = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: targetDate)
    let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)

    let request = UNNotificationRequest(identifier: activity.id.uuidString, content: content, trigger: trigger)

    let center = UNUserNotificationCenter.current()
    center.add(request) { error in
        if let error = error {
            print("Error scheduling notification: \(error.localizedDescription)")
        } else {
            print("Notification scheduled for \(targetDate)")
        }
    }
}
