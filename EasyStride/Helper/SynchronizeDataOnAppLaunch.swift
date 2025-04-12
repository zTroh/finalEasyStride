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

//@MainActor
//func fetchRoutineAndRemindersForToday(using modelContext: ModelContext) async -> [ActivityTaskModel] {
//    do {
//        // 🔹 Fetch all ActivityTaskModel items that are either routines or reminders
//        let result: [ActivityTaskModel] = try modelContext.fetch(
//            FetchDescriptor<ActivityTaskModel>(
//                predicate: ActivityTaskModel.returnReminderAndRoutines()
//            )
//        )
//        
//        // 🔹 Filter all reminders
//        let reminders = result.filter { $0.reminder != nil }
//        
//        // 🔹 Filter all routines that match today’s date
//        let routines = result.filter {
//            $0.routine != nil &&
//            Calendar.current.isDateInToday($0.routine!.startDate)
//        }
//
//        // 🔹 Combine both arrays into one result
//        return reminders + routines
//        
//    } catch {
//        // 🔴 If fetching fails, return an empty list
//        return []
//    }
//}
//



// MARK: - Synchronize Activity Tasks with Routines
@MainActor
func synchronizeActivityTasks(
    routines: [RoutineDataModel],
    activityTasks: [ActivityTaskModel],
    modelContext: ModelContext
) {
//    let fakeNow = Calendar.current.date(from: DateComponents(year: 2025, month: 4, day: 13))!

    for routine in routines {
        print("... synchronizing routine \(routine.activityText)")
        // Check if an ActivityTaskModel with the same routine ID already exists
        if !activityTasks.contains(where: { $0.id == routine.id }) {
            // Create a new ActivityTaskModel if no match is found
            let newActivityTask = ActivityTaskModel(
                id: UUID(),
                name: routine.activityText,
                colorHex: routine.colorHex,
                startDate: Date(),
                startTime: routine.time ?? Date(),
                complationTime: nil, daysOfWeek: routine.selectedDays,
                taskType: .routine, notes: routine.notes,
                endDate: routine.endDate ?? Date(),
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
                        Calendar.current.isDate(activityTask.startDate, inSameDayAs: date)
                    }

                    // 🔹 **Only insert if no matching task is found**
                    if existingTask == nil {
                        let newActivityTask = ActivityTaskModel(
                            id: UUID(),
                            name: reminder.activityText,
                            colorHex: reminder.colorHex,
                            startDate: date,
                            startTime: reminder.time ?? Date(),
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
