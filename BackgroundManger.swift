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
                $0.isCompleteString == true && $0.startDate < today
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
        let newAccomplishedGoalMessages = AppConstants.AppMessage.accomplishedGoalMessages.randomElement() ?? "Keep pushing towards your goals!"
        let newIncompleteGoalMessages = AppConstants.AppMessage.incompleteGoalMessages.randomElement() ?? "Don't give up, tomorrow is another chance!"
        let newPartiallyAccomplishedMessages = AppConstants.AppMessage.partiallyAccomplishedMessages.randomElement() ?? "You're making progress, keep it up!"
        let newHeaderMessage = AppConstants.AppMessage.headerMessage.randomElement() ?? "Stay focused and keep striving!"
        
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
            return ("", "", "", "") // Already cleaned up today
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
    
    
    
}
