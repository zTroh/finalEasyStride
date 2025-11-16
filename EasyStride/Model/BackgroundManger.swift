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
	func createEasyStrideForNonComplatedTasks() async {
		let calendar = Calendar.current
		let today = calendar.startOfDay(for: Date())
		
		// Get yesterday's date
		guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today) else {
			print("❌ Failed to calculate yesterday's date")
			return
		}
		
		// Fetch only tasks from yesterday (between start of yesterday and start of today)
		let fetchOldDescriptor = FetchDescriptor<ActivityTaskModel>(
			predicate: #Predicate {
				$0.startDate >= yesterday && 
				$0.startDate < today && 
				$0.isDeleted == false
			}
		)

		do {
			let items = try modelContext.fetch(fetchOldDescriptor)
			
			print("📋 Found \(items.count) tasks from yesterday")
			
			// Check if there are any tasks and if ALL of them are incomplete
			guard !items.isEmpty else {
				print("ℹ️ No tasks from yesterday to process")
				return
			}
			
			// Check if all items are incomplete (isCompleteString == false)
			let allIncomplete = items.allSatisfy { $0.isCompleteString == false }
			
			if allIncomplete {
				print("❌ All \(items.count) tasks from yesterday are incomplete")
				
				// Check if an EasyStride entry already exists for yesterday
				let easyStrideFetchDescriptor = FetchDescriptor<EasyStride>(
					predicate: #Predicate { 
						$0.date >= yesterday && $0.date < today
					}
				)
				
				let existingEasyStrides = try modelContext.fetch(easyStrideFetchDescriptor)
				
				if existingEasyStrides.isEmpty {
					// Create a new EasyStride entry for yesterday with .xmark status
					let dayOfMonth = calendar.component(.day, from: yesterday)
					let newEasyStride = EasyStride(
						date: yesterday,
						dayOfMonth: dayOfMonth,
						status: .xmark,
						dateMarked: Date(),
						stateString: Status.xmark.rawValue
					)
					
					modelContext.insert(newEasyStride)
					try modelContext.save()
					
					print("✅ Created EasyStride with .xmark status for yesterday (\(yesterday))")
				} else {
					print("ℹ️ EasyStride entry already exists for yesterday")
				}
			} else {
				print("✅ At least one task from yesterday was completed - no EasyStride .xmark needed")
			}
		} catch {
			print("❌ Failed to process yesterday's tasks: \(error.localizedDescription)")
		}

	}




    // MARK: - Cleanup: Remove Old or Unused ActivityTaskModel Records
    
    /// Asynchronously deletes ActivityTaskModel entries that:
    /// - are marked as complete (isCompleteString == true)
    /// - and have a startDate earlier than today
    ///
    /// This cleanup helps reduce memory usage by removing obsolete data.
    
    func cleanUpOldActivityTasks() async {

        let today = Calendar.current.startOfDay(for: Date())

        let fetchOldDescriptor = FetchDescriptor<ActivityTaskModel>(
            predicate: #Predicate {
				$0.isCompleteString == false && $0.startDate < today && $0.isReminder == false
            }
        )
		let fetchDeletedActivitiesDescriptor = FetchDescriptor<ActivityTaskModel>(
			predicate: #Predicate { $0.isDeleted == true && $0.startDate < today}
		)

		let fetchRoutineDescriptor = FetchDescriptor<RoutineDataModel>(
			predicate: #Predicate {
				$0.isDeleted == true && $0.startDate < today
			}
		)

		let fetchCategoryDescriptor = FetchDescriptor<CategoryModel>(
			predicate: #Predicate {
				$0.isDeleted == true && $0.startDate < today
			}
		)


        do {
            // Fetch the items safely
            let items = try modelContext.fetch(fetchOldDescriptor)
			let routineItems = try modelContext.fetch(fetchRoutineDescriptor)
			let activitiesItems = try modelContext.fetch(fetchDeletedActivitiesDescriptor)
			let categoryItems = try modelContext.fetch(fetchCategoryDescriptor)

            // Loop over the non-optional array
            for item in items {
                modelContext.delete(item)
            }

			for routineItem in routineItems {
				modelContext.delete(routineItem)
			}
			for activitiesItem in activitiesItems {
				modelContext.delete(activitiesItem)
			}
			for categoryItem in categoryItems {
				modelContext.delete(categoryItem)
			}
            // 4️⃣ Persist the changes to disk
            try modelContext.save()
            print("🧹 Deleted \(items.count) old/unused ActivityTaskModel items.")
			print("🧹 Deleted \(routineItems.count) old/unused routine items.")
			print("🧹 Deleted \(activitiesItems.count) old/unused activitiesItems items.")
        } catch {
            // ❌ Log any error encountered during the fetch/delete operation
            print("❌ Failed to delete old ActivityTaskModel items: \(error.localizedDescription)")
        }
        
    }


    func resetData() async {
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
     func deleteSoftDeletedActivityTasks() throws {
		print("deleteSoftDeletedActivityTasks")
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
     func deleteSoftDeletedRoutines() throws {
		print("deleteSoftDeletedRoutines")
        let descriptor = FetchDescriptor<RoutineDataModel>(
            predicate: #Predicate<RoutineDataModel> { $0.isDeletedString == "isDeleted" }
        )
        let items = try modelContext.fetch(descriptor)
        items.forEach { modelContext.delete($0) }
    }






    /// Permanently deletes soft-deleted CategoryModel records from SwiftData.
    ///
    /// These categories are marked as deleted in the app but still stored until this cleanup runs.
     func deleteSoftDeletedCategories() throws {
		print("deleteSoftDeletedCategories")
        let descriptor = FetchDescriptor<CategoryModel>(
            predicate: #Predicate<CategoryModel> { $0.isDeletedString == "isDeleted"}
        )
        let items = try modelContext.fetch(descriptor)
        items.forEach { modelContext.delete($0) }
    }

	/// Synchronizes routine-generated activity tasks for the current and upcoming week.
	/// 
	/// This method:
	/// - Loads routines scheduled for today and activity tasks from today onward.
	/// - Iterates each routine and expands it into concrete ActivityTaskModel items for
	///   the next 7 days, but only on the days matching the routine’s selected weekdays.
	/// - Avoids creating duplicates by checking if a task already exists for the same routine and date.
	/// - Associates each created task back to its originating routine and inserts it into the model context.
	/// - Optionally schedules local notifications for newly created tasks, if notifications are enabled.
	/// - Attempts to persist all changes to storage and reports any failure via the onError closure.
	///
	/// Parameters:
	/// - weekStart: The week start preference (e.g., Sunday or Monday). Currently unused in the logic,
	///   but kept for signature consistency and future extension where week calculations may depend on it.
	/// - onError: An optional closure that receives an AppAlert if a fetch or save error occurs.
	///
	/// Behavior:
	/// - Fetches routines that are active today using RoutineDataModel.currentDayPredicate().
	/// - Fetches activity tasks from today onward using ActivityTaskModel.fromTodayOnwardPredicate().
	/// - For each routine, computes the next 7 calendar days and checks if each day’s weekday is
	///   included in the routine’s selectedDays string (comma-separated integers).
	/// - For qualifying days, creates a new ActivityTaskModel only if one does not already exist
	///   for the same routine and calendar day.
	/// - If notifications are enabled (checked via UserDefaults), removes any existing scheduled
	///   notification with the same identifier and schedules a new one for the created task.
	/// - Saves all changes at the end. If saving fails, the provided onError closure is called.
	///
	/// Side Effects:
	/// - Inserts new ActivityTaskModel records into the SwiftData model context.
	/// - Establishes relationships between routines and their generated tasks.
	/// - Schedules or updates local notifications for newly created tasks.
	/// - Persists data changes by saving the model context.
	///
	/// Error Handling:
	/// - Any fetch errors for routines or tasks are caught and surfaced through the onError closure.
	/// - Save errors are handled by attemptSaveContext(context:onError:), which calls onError if provided.
	///
	/// Threading:
	/// - This method is isolated to the BackgroundManger actor and should be called with `await`.
	///
	/// Persistence:
	/// - Changes are saved to the underlying SwiftData store if insertions occur.
	///
	/// Preconditions:
	/// - modelContext must be valid and available within the BackgroundManger actor.
	/// - RoutineDataModel and ActivityTaskModel types must provide the referenced predicates.
	///
	/// Postconditions:
	/// - For the next 7 days, each routine will have at most one task per qualifying day created
	///   when none existed previously.
	/// - New tasks are linked to their routines and optionally have notifications scheduled.
	///
	/// Notes:
	/// - The selectedDays parsing expects a comma-separated list of weekday integers
	///   (1 = Sunday, 2 = Monday, ... 7 = Saturday).
	/// - The `weekStart` parameter is currently not used to alter behavior but may influence
	///   future calendar calculations (e.g., rolling windows aligned to user’s week preference).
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
                    // 🧼 Clear any pre-existing notifications with the same ID to avoid duplicates
					removeNotification(for: newTask.id)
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


    func deduplicateTodayRoutineTasks() async {
        do {
            // Fetch activities (from today onward)
            let activities = try fetchActivityTasksForToday()

            // Build a composite key of (activityText/name, startOfDay(startDate), routine.id)
            // Note: The property in ActivityTaskModel appears to be `name` (mapped from routine.activityText when created)
            let calendar = Calendar.current
            let grouped = Dictionary(grouping: activities) { task -> String in
                let nameKey = task.activityText.trimmingCharacters(in: .whitespacesAndNewlines)
                let dayKey = calendar.startOfDay(for: task.startDate)
                let routineID = task.routine?.id.uuidString ?? "nil"
                return "\(nameKey)|\(dayKey.timeIntervalSince1970)|\(routineID)"
            }

            var deletions = 0

            for (_, group) in grouped {
                // Only interested if we have duplicates (2+)
                guard group.count > 1 else { continue }

                // Deterministically keep one, delete the rest.
                // We'll keep the one with the smallest UUID string to ensure stability across runs.
                let sortedByID = group.sorted { lhs, rhs in
                    lhs.id.uuidString < rhs.id.uuidString
                }
                // Keep the first, delete the remaining
                let toKeep = sortedByID.first
                let toDelete = sortedByID.dropFirst()

                for item in toDelete {
                    modelContext.delete(item)
                    deletions += 1
                }

                // Optional: you could log what was kept for debugging
                if let kept = toKeep {
                    // print("Keeping duplicate representative: \(kept.id) - \(kept.name ?? "") on \(kept.startDate)")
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

