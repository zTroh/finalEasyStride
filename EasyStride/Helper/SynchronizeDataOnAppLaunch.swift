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
    weekStart:  WeekStart,
    onError: ((AppAlert) -> Void)? = nil
) {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date())
    let notificationsEnabled = UserDefaults.standard.bool(forKey: "notificationsEnabled")
    
    for routine in routines {
        // 🧩 Parse selected days from the routine (e.g., "1,3,5")
        let selectedDayInts = routine.selectedDays
            .split(separator: ",")
            .compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }

        // 🔁 Loop through the next 7 days
        for offset in 0..<7 {
            // 📆 Get the current date in this loop
            guard let currentDate = calendar.date(byAdding: .day, value: offset, to: today) else { continue }
            
            // 📅 Determine the weekday of the current date
            var weekday = calendar.component(.weekday, from: currentDate)
            
            // ⚙️ Adjust weekday based on weekStart (e.g., turn Sunday = 1 into 7 if week starts on Monday)
            if weekStart == .monday {
                weekday = weekday == 1 ? 7 : weekday - 1
            }

            // ✅ Check if the weekday is one of the selectedDays
            guard selectedDayInts.contains(weekday) else { continue }

            // 🚫 Check if this routine already has a task for this date
            let alreadyExists = activityTasks.contains {
                $0.routine?.id == routine.id &&
                Calendar.current.isDate($0.startDate, inSameDayAs: currentDate)
            }

            guard !alreadyExists else { continue }

            // 🆕 Create a new ActivityTaskModel for this date
            let newTask = ActivityTaskModel(
                id: UUID(),
                name: routine.activityText,
                colorHex: routine.colorHex,
                startDate: currentDate,
                startTime: routine.time ?? Date(),
                complationTime: nil,
                daysOfWeek: routine.selectedDays,
                taskType: .routine,
                notes: routine.notes,
                endDate: routine.endDate ?? Date(),
                category: routine.category
            )

            // 🔗 Link the task to its routine
            newTask.routine = routine
            routine.activityTaskModel?.append(newTask)

            // 💾 Insert task into SwiftData
            modelContext.insert(newTask)

            // 🔔 Schedule notification if enabled
            if notificationsEnabled {
                let idString = newTask.id.uuidString
                UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [idString])
                UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [idString])
                scheduleNotification(for: newTask, titlle: newTask.taskType ?? .routine)
            }
        }
    }

    // 💾 Save changes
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

