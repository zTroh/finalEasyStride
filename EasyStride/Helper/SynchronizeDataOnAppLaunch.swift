//
//  SynchronizeDataOnAppLaunch.swift
//  EasyStride
//
//  Created by Zlanny on 1/21/25.
//

import SwiftUI
import SwiftData

// MARK: - Fetch Routines for Today
@MainActor
func fetchRoutinesForToday(using modelContext: ModelContext) async -> [RoutineDataModel] {
    do {
        return try modelContext.fetch(FetchDescriptor<RoutineDataModel>(predicate: RoutineDataModel.currentDayPredicate()))
    } catch {
        return []
    }
}

// MARK: - Fetch Activity Tasks for Today
@MainActor
func fetchActivityTasksForToday(using modelContext: ModelContext) async -> [ActivityTaskModel] {
    
    do {
        return try modelContext.fetch(FetchDescriptor<ActivityTaskModel>(predicate: ActivityTaskModel.currentPredicate()))
    } catch {
        return []
    }
}

// MARK: - Fetch Activity Tasks for Today
@MainActor
func fetchEasyStrideModelForToday(using modelContext: ModelContext) async -> [EasyStride] {
    do {
        return try modelContext.fetch(FetchDescriptor<EasyStride>(predicate: EasyStride.currentPredicate()))
    } catch {
        return []
    }
}


@MainActor
func synchronizeActivityTasks(
    routines: [RoutineDataModel],
    activityTasks: [ActivityTaskModel],
    modelContext: ModelContext,
    onError: ((AppAlert) -> Void)? = nil
) {
    // ✅ Read the user's setting from UserDefaults
    let notificationsEnabled = UserDefaults.standard.bool(forKey: "notificationsEnabled")
    
    for routine in routines {
        if !activityTasks.contains(where: { $0.routine?.id == routine.id }) {
            let newActivityTask = ActivityTaskModel(
                id: UUID(),
                name: routine.activityText,
                colorHex: routine.colorHex,
                startDate: Date(),
                startTime: routine.time ?? Date(),
                complationTime: nil,
                daysOfWeek: routine.selectedDays,
                taskType: .routine,
                notes: routine.notes,
                endDate: routine.endDate ?? Date(),
                category: routine.category
            )
            newActivityTask.routine = routine
            modelContext.insert(newActivityTask)

            // ✅ Only schedule notifications if user enabled them
            if notificationsEnabled {
                UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [newActivityTask.id.uuidString])
                UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [newActivityTask.id.uuidString])
                scheduleNotification(for: newActivityTask, titlle: newActivityTask.taskType ?? .routine)
            }
        }
    }
    
    attemptSaveContext(context: modelContext, onError: onError)
}


// Usage in your scheduling function
func scheduleNotification(for activity: ActivityTaskModel, titlle: TaskType) {
    // Assuming activity.startDate contains the date and activity.startTime contains the time
    guard let targetDate = Calendar.current.combine(date: activity.startDate, with: activity.startTime) else {
        print("Error combining date and time")
        return
    }

    let content = UNMutableNotificationContent()
    content.title = titlle.rawValue.uppercased()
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

