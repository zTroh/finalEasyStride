//
//  BackgroundManger.swift
//  EasyStride
//
//  Created by Zlanny on 7/25/25.
//

import SwiftUI
import SwiftData

@ModelActor
actor BackgroundManger {
    // MARK: - Cleanup: Remove Old or Unused ActivityTaskModel Records
    
    /// Asynchronously deletes ActivityTaskModel entries that:
    /// - are marked as complete (isCompleteString == true)
    /// - and have a startDate earlier than today
    ///
    /// This cleanup helps reduce memory usage by removing obsolete data.
    
    func cleanUpOldActivityTasks() async {
        print(">>> Cleaning up old activity tasks...")
        let today = Calendar.current.startOfDay(for: Date())
        // 1️⃣ Create a SwiftData FetchDescriptor with a predicate:
        // - Only include tasks that are completed (isCompleteString == true)
        // - And whose startDate is in the past
        let fetchDescriptor = FetchDescriptor<ActivityTaskModel>(
            predicate: #Predicate {
                $0.isCompleteString == false && $0.startDate < today
            }
        )
        do {
            // Fetch the items safely
            let items = try modelContext.fetch(fetchDescriptor)
            
            // Loop over the non-optional array
            for item in items {
                modelContext.delete(item)
            }
            // 4️⃣ Persist the changes to disk
            try modelContext.save()
            print("🧹 Deleted \(items.count) old/unused ActivityTaskModel items.")
        } catch {
            // ❌ Log any error encountered during the fetch/delete operation
            print("❌ Failed to delete old ActivityTaskModel items: \(error.localizedDescription)")
        }
        
    }
    
    // MARK: - Cleanup: Remove Old Unused EasyStride Records
    /// Asynchronously deletes EasyStride entries where stateString == "None"
    /// (typically unused, placeholder, or irrelevant data that should be purged).
    
    func cleanUpOldEasyStride() {
        print(">>> Cleaning up old EasyStride...")
        let fetchDescriptor = FetchDescriptor<EasyStride>(
            predicate: #Predicate { $0.stateString == "None" }
        )
        do {
            // 📦 Fetch matching EasyStride items
            let items = try modelContext.fetch(fetchDescriptor)
            
            // 🗑 Delete each item
            items.forEach { modelContext.delete($0) }
            
            // 💾 Save the deletion
            try modelContext.save()
            
            print("🧹 Deleted \(items.count) EasyStride items with state == 'None'.")
        } catch {
            print("❌ Failed to delete EasyStride records: \(error.localizedDescription)")
        }
        
    }
    // MARK: - Fetch User Default Messages in Background
    /// Fetches or generates default messages for the current date.
    /// Also deletes soft-deleted SwiftData items once per day in the background.
    func fetchDefaultMessages() async ->  (accomplished: String, incomplete: String, partiall: String, header: String){
        print(">>> Fetching default messages...")
        let userDefaults = UserDefaults.standard
        let currentDate = Date()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: currentDate)
        
        // ✅ Skip message regeneration if already done today
        if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
           calendar.isDate(lastSavedDate, inSameDayAs: currentDate) {
            return ("", "", "", "")
        }
        
        // ✅ Generate fresh motivational messages
        let newAccomplishedGoalMessages = AppConstants.AppMessage.accomplishedGoalMessages.randomElement() ?? "DEFAULT MESSAGE: You did it! Keep going!"
        let newIncompleteGoalMessages = AppConstants.AppMessage.incompleteGoalMessages.randomElement() ?? "DEFAULT MESSAGE: You're not done yet! Keep going!"
        let newPartiallyAccomplishedMessages = AppConstants.AppMessage.partiallyAccomplishedMessages.randomElement() ?? "DEFAULT MESSAGE: You're making progress! Keep going!"
        let newHeaderMessage = AppConstants.AppMessage.headerMessage.randomElement() ?? "DEFAULT MESSAGE: Keep moving forward!"
        
        // ✅ Save new messages to UserDefaults
        userDefaults.set(currentDate, forKey: AppConstants.UserDefault.AppStorage.currentDate)
        userDefaults.set(newAccomplishedGoalMessages, forKey: AppConstants.UserDefault.AppStorage.accomplishedGoalMessages)
        userDefaults.set(newIncompleteGoalMessages, forKey: AppConstants.UserDefault.AppStorage.incompleteGoalMessages)
        userDefaults.set(newPartiallyAccomplishedMessages, forKey: AppConstants.UserDefault.AppStorage.partiallyAccomplishedMessages)
        userDefaults.set(newHeaderMessage, forKey: AppConstants.UserDefault.AppStorage.headerMessage)
        userDefaults.synchronize()
        
        // ✅ Perform soft-deletion cleanup only once per day
        let lastCleanupKey = AppConstants.UserDefault.AppStorage.deleteOncePerDayKey
        if let lastCleanupDate = userDefaults.object(forKey: lastCleanupKey) as? Date,
           calendar.isDate(lastCleanupDate, inSameDayAs: today) {
            return (newAccomplishedGoalMessages, newIncompleteGoalMessages, newPartiallyAccomplishedMessages, newHeaderMessage) // Already cleaned up today
        }
        
        do {
            try deleteSoftDeletedActivityTasks()
            try deleteSoftDeletedRoutines()
            try deleteSoftDeletedCategories()
            
            try modelContext.save()
            userDefaults.set(today, forKey: lastCleanupKey)
        } catch {
            print("❌ Failed to delete old items: \(error.localizedDescription)")
        }
        
        return (newAccomplishedGoalMessages, newIncompleteGoalMessages, newPartiallyAccomplishedMessages, newHeaderMessage)
    }
    // MARK: - Cleanup: Soft-Deleted Data Purge
    /// Permanently deletes soft-deleted ActivityTaskModel records from SwiftData.
    ///
    /// These are items that have their isDeletedString set to "isDeleted", which means
    /// they've been marked for deletion but not yet removed from storage.
    private func deleteSoftDeletedActivityTasks() throws {
        let descriptor = FetchDescriptor<ActivityTaskModel>(
            predicate: #Predicate<ActivityTaskModel> { $0.isDeletedString == "isDeleted" }
        )
        let items = try modelContext.fetch(descriptor)
        items.forEach { modelContext.delete($0) }
    }
    /// Permanently deletes soft-deleted RoutineDataModel records.
    ///
    /// These are routines marked as deleted (isDeletedString == "isDeleted"),
    /// typically hidden from the UI but still stored in SwiftData.
    private func deleteSoftDeletedRoutines() throws {
        let descriptor = FetchDescriptor<RoutineDataModel>(
            predicate: #Predicate<RoutineDataModel> { $0.isDeletedString == "isDeleted" }
        )
        let items = try modelContext.fetch(descriptor)
        items.forEach { modelContext.delete($0) }
    }
    /// Permanently deletes soft-deleted CategoryModel records from SwiftData.
    ///
    /// These categories are marked as deleted in the app but still stored until this cleanup runs.
    private func deleteSoftDeletedCategories() throws {
        let descriptor = FetchDescriptor<CategoryModel>(
            predicate: #Predicate<CategoryModel> { $0.isDeletedString == "isDeleted"}
        )
        let items = try modelContext.fetch(descriptor)
        items.forEach { modelContext.delete($0) }
    }
    
    func synchronizeActivityTasks(weekStart:  WeekStart, onError: ((AppAlert) -> Void)? = nil) async {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let notificationsEnabled = UserDefaults.standard.bool(forKey: "notificationsEnabled")
        var routines: [RoutineDataModel] = []
        var activityTasks: [ActivityTaskModel] = []

        // 🧪 Fetch required models safely
        do {
            routines = try fetchRoutinesForToday()
            activityTasks = try fetchActivityTasksForToday()
        } catch {
            print("❌ Error fetching models: \(error.localizedDescription)")
            onError?(AppAlert(title: "Data Fetch Failed", message: error.localizedDescription, cancelText: "Cancel"))
            return
        }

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
    
    // MARK: - Fetch Routines for Today
    private func fetchRoutinesForToday() throws ->  [RoutineDataModel] {
        do {
            return try modelContext.fetch(FetchDescriptor<RoutineDataModel>(predicate: RoutineDataModel.currentDayPredicate()))
        } catch {
            return []
        }
    }

    // MARK: - Fetch Activity Tasks for Today
    private func fetchActivityTasksForToday() throws ->  [ActivityTaskModel] {
        do {
            return try modelContext.fetch(FetchDescriptor<ActivityTaskModel>(predicate: ActivityTaskModel.currentPredicate()))
        } catch {
            return []
        }
    }

}
