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
func fetchComplatedActivityForToday(using modelContext: ModelContext) async -> [ActivityTaskModel] {
    
    do {
        return try modelContext.fetch(FetchDescriptor<ActivityTaskModel>(predicate: ActivityTaskModel.complatedActivity()))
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
func fetchRemindersForToday(using modelContext: ModelContext) async -> [ReminderDataModel] {
    do {
        return try modelContext.fetch(FetchDescriptor<ReminderDataModel>(predicate: ReminderDataModel.currentPredicate()))
    } catch {
        return []
    }
}

@MainActor
func fetchRoutineAndRemindersForToday(using modelContext: ModelContext) async -> [ActivityTaskModel] {
    do {
        // 🔹 Fetch all ActivityTaskModel items that are either routines or reminders
        let result: [ActivityTaskModel] = try modelContext.fetch(
            FetchDescriptor<ActivityTaskModel>(
                predicate: ActivityTaskModel.returnReminderAndRoutines()
            )
        )
        
        // 🔹 Get the first reminder from the fetched list (if any)
        let reminder = result.first(where: { $0.reminder != nil })
        
        // 🔹 Get the first routine that matches today's date
        let routine = result.first(where: {
            $0.routine != nil &&
            Calendar.current.isDateInToday($0.startTime) // ✅ Safer date comparison ignoring time
        })
        
        // 🔹 Combine non-nil reminder and routine into an array
        return [reminder, routine].compactMap { $0 } // ✅ Removes any nil values safely
        
    } catch {
        // 🔴 If an error occurs during fetching, return an empty list
        return []
    }
}



// MARK: - Synchronize Activity Tasks with Routines
@MainActor
func synchronizeActivityTasks(
    routines: [RoutineDataModel],
    activityTasks: [ActivityTaskModel],
    modelContext: ModelContext
) {
    for routine in routines {
        // Check if an ActivityTaskModel with the same routine ID already exists
        if !activityTasks.contains(where: { $0.routine?.id == routine.id }) {
            // Create a new ActivityTaskModel if no match is found
            let newActivityTask = ActivityTaskModel(
                id: UUID(),
                name: routine.text,
                colorHex: routine.colorHex,
                startTime: Date(), // Current date
                complationTime: nil,
                daysOfWeek: routine.selectedDays,
                taskType: .routine,
                notes: routine.notes,
                category: routine.category
            )
            newActivityTask.routine = routine
            modelContext.insert(newActivityTask)
        }
    }
    saveContext(modelContext: modelContext)
}

@MainActor
func synchronizeActivityTasksWithReminders(
    reminders: [ReminderDataModel],
    modelContext: ModelContext
) {
    Task {
        do {
            // 🔹 **Fetch latest ActivityTaskModel objects from SwiftData**
            let existingTasks = try modelContext.fetch(FetchDescriptor<ActivityTaskModel>())

            for reminder in reminders {
                let generatedDates = generateRecurringDates(for: reminder)
                let datesToProcess = generatedDates.isEmpty ? [reminder.startDate] : generatedDates

                for date in datesToProcess {
                    // 🔹 **Check if an ActivityTaskModel already exists in the database**
                    let existingTask = existingTasks.first { activityTask in
                        activityTask.reminder?.id == reminder.id &&
                        Calendar.current.isDate(activityTask.startTime, inSameDayAs: date)
                    }

                    // 🔹 **Only insert if no matching task is found**
                    if existingTask == nil {
                        let newActivityTask = ActivityTaskModel(
                            id: UUID(),
                            name: reminder.text,
                            colorHex: reminder.colorHex,
                            startTime: date,
                            complationTime: nil,
                            daysOfWeek: nil,
                            taskType: .reminder,
                            notes: reminder.notes,
                            category: reminder.category
                        )
                        newActivityTask.reminder = reminder
                        modelContext.insert(newActivityTask)
                    }
                }
            }

            // 🔹 **Save changes to persist updates**
            saveContext(modelContext: modelContext)

        } catch {
            print("❌ Error fetching existing ActivityTaskModels: \(error)")
        }
    }
}
