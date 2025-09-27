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
                $0.isCompleteString == false && !$0.isReminder  && $0.startDate < today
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
	
    func resetData() async {
        print(">>> Resetting data...")
        let today = Calendar.current.startOfDay(for: Date())
        // 1️⃣ Create a SwiftData FetchDescriptor with a predicate:
        // - Only include tasks that are completed (isCompleteString == true)
        // - And whose startDate is in the past

        do {
            // Fetch the items safely
            let activities = try modelContext.fetch(FetchDescriptor<ActivityTaskModel>())
            let routines = try modelContext.fetch(
                FetchDescriptor<RoutineDataModel>())
            let easyStridesData = try modelContext.fetch(
                    FetchDescriptor<EasyStride>()
            )
            let category = try modelContext.fetch(
                FetchDescriptor<CategoryModel>()
            )

            // Loop over the non-optional array
            for itemActivities in activities {
                modelContext.delete(itemActivities)
            }
            // Loop over the non-optional array
            for itemRoutines in routines {
                modelContext.delete(itemRoutines)
            }
            // Loop over the non-optional array
            for itemeAsyStridesData in easyStridesData {
                modelContext.delete(itemeAsyStridesData)
            }
            // Loop over the non-optional array
            for categoryData in category {
                modelContext.delete(categoryData)
            }
            // 4️⃣ Persist the changes to disk
            try modelContext.save()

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
    /// These are items that have their isDeletedString set to "isDeleted" which means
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
    
    /// Synchronizes routine-based `ActivityTaskModel` entries for the next 7 days based on the routine's selected days.
    /// If an `ActivityTaskModel` already exists for a routine on a specific date, it will not be duplicated.
    /// Notifications are scheduled if enabled in UserDefaults.
    func synchronizeActivityTasks(weekStart: WeekStart, onError: ((AppAlert) -> Void)? = nil) async {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let notificationsEnabled = UserDefaults.standard.bool(
            forKey: AppConstants.UserDefault.AppStorage.notificationsEnabled)

        // Models to be populated with today's routines and existing tasks
        var routines: [RoutineDataModel] = []
        var activityTasks: [ActivityTaskModel] = []

        // 🧪 Attempt to fetch routines and today's existing tasks. Handle any errors gracefully.
        do {
            routines = try fetchRoutinesForToday()
            activityTasks = try fetchActivityTasksForToday()
        } catch {
            print("❌ Error fetching models: \(error.localizedDescription)")
            onError?(AppAlert(
                title: "Data Fetch Failed",
                message: error.localizedDescription,
                cancelText: "Cancel"
            ))
            return
        }

        // 🔁 Iterate through each routine
        for routine in routines {
            // 🧩 Convert the selectedDays string (e.g. "1,3,5") into an array of weekday integers
            let selectedDayInts = routine.selectedDays
                .split(separator: ",")
                .compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }

            // 🔁 Loop through the next 7 calendar days
            for offset in 0..<7 {
                print("is this working")
                // 📆 Generate the specific date for this iteration
                guard let currentDate = Calendar.current.date(byAdding: .day, value: offset, to: today) else { continue }

                // 📅 Get the weekday number (1 = Sunday, 2 = Monday, ...)
                let weekday = Calendar.current.component(.weekday, from: currentDate)

                // ✅ Proceed only if this weekday is part of the routine's selected days
                guard selectedDayInts.contains(weekday) else { continue }

                // 🔍 Check if this routine already has a task scheduled on this day to avoid duplicates
                let alreadyExists = activityTasks.contains {
                    $0.routine?.id == routine.id &&
                    Calendar.current.isDate($0.startDate, inSameDayAs: currentDate)
                }

                // 🚫 Skip creation if a task already exists for this date
                guard !alreadyExists else { continue }

                // 🆕 Create a new ActivityTaskModel instance for this day
                let newTask = ActivityTaskModel(
                    id: UUID(),
                    name: routine.activityText,
                    colorHex: routine.colorHex,
                    startDate: currentDate,
                    startTime: routine.time ?? Date(), // Fallback to now if no time is set
                    complationTime: nil,
                    daysOfWeek: routine.selectedDays,
                    taskType: .routine,
                    notes: routine.notes,
                    endDate: routine.endDate ?? Date(),
                    category: routine.category
                )

                // 🔗 Link the new task back to the routine
                newTask.routine = routine
                routine.activityTaskModel?.append(newTask)

                // 💾 Insert the new task into SwiftData
                modelContext.insert(newTask)

                // 🔔 If notifications are enabled, schedule one for the new task
                if notificationsEnabled {
                    let idString = newTask.id.uuidString

                    // 🧼 Clear any pre-existing notifications with the same ID to avoid duplicates
                    UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [idString])
                    UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [idString])

                    // 🔔 Schedule new notification
					scheduleNotification(
						for: newTask,
						title: newTask.taskType ?? .routine
					)
                }
            }
        }

        // 💾 Save all changes to the data model, handling any errors via provided closure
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
            return try modelContext.fetch(FetchDescriptor<ActivityTaskModel>(predicate: ActivityTaskModel.fromTodayOnwardPredicate()))
        } catch {
            return []
        }
    }

    /// Deletes duplicate routine-linked ActivityTaskModel entries scheduled for the current day.
    /// 
    /// This routine looks only at tasks whose `startDate` falls within the current calendar day,
    /// and that are associated with a `RoutineDataModel` (`routine != nil`). It groups tasks by
    /// their routine identifier and removes duplicates according to the following rules:
    /// - If at least one task in a duplicate group is completed (`isCompleteString == true`),
    ///   all incomplete duplicates are deleted, preserving completed ones.
    /// - If none are completed (all incomplete), it deterministically deletes exactly one
    ///   duplicate by sorting the group by UUID and removing the item with the highest UUID.
    /// 
    /// After performing deletions, the method saves the model context only if there were changes.
    /// Any fetch or save errors are caught and logged.
    ///
    /// Behavior details:
    /// - Date range considered: from the start of today to one second before the start of tomorrow.
    /// - Scope: Only tasks with a non-nil `routine`.
    /// - Grouping key: `routine?.id`.
    /// - Deterministic duplicate resolution when all are incomplete: keeps all but one, removing
    ///   the lexicographically greatest UUID.
    /// 
    /// Side effects:
    /// - Deletes selected `ActivityTaskModel` records from the model context.
    /// - Persists changes to storage if deletions occurred.
    /// - Prints error information to the console if an operation fails.
    ///
    /// Preconditions:
    /// - `modelContext` must be valid and accessible within the actor context.
    /// 
    /// Postconditions:
    /// - At most one incomplete task per routine remains for today when no task is completed.
    /// - If a completed task exists for a routine today, only completed tasks remain for that routine today.
    ///
    /// Note:
    /// - This method operates synchronously on the actor's executor and should be called from within
    ///   the `BackgroundManger` actor context to maintain data consistency.
    func deduplicateTodayRoutineTasks() async {
        
        do {
            // Fetch activities (from today onward), then narrow strictly to "today"
            let activities = try fetchActivityTasksForToday()
            
            // Group by routine id
            let grouped = Dictionary(grouping: activities) { task in
                task.routine?.id
            }
            
            var deletions = 0
            
            for (_, group) in grouped {
                // Only interested if we have duplicates (2+)
                guard group.count > 1 else { continue }
                
                // Prefer keeping completed ones; delete incomplete duplicates
                let completed = group.filter { $0.isCompleteString == true }
                let incomplete = group.filter { $0.isCompleteString == false }
                
                if !completed.isEmpty {
                    // If there is at least one completed, delete all incomplete
                    for item in incomplete {
                        modelContext.delete(item)
                        deletions += 1
                    }
                } else {
                    // All are incomplete. Delete only one duplicate deterministically.
                    // Deterministic by id only, since all other fields are equal.
                    let sortedByID = group.sorted { lhs, rhs in
                        lhs.id.uuidString < rhs.id.uuidString
                    }
                    
                    // Choose one to delete. Here we delete the item with the highest UUID.
                    if let toDelete = sortedByID.last {
                        modelContext.delete(toDelete)
                        deletions += 1
                    }
                }
            }
            
            if deletions > 0 {
                try modelContext.save()
            }
        } catch {
            print("❌ Failed to fetch today items: \(error.localizedDescription)")
        }
    }
}
