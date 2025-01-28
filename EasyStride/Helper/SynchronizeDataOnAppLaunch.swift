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
func fetchRemindersForToday(using modelContext: ModelContext) async -> [ReminderDataModel] {
    do {
        return try modelContext.fetch(FetchDescriptor<ReminderDataModel>(predicate: ReminderDataModel.currentPredicate()))
    } catch {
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
// MARK: - Synchronize Activity Tasks with Reminders
@MainActor
func synchronizeActivityTasksWithReminders(
    reminders: [ReminderDataModel],
    activityTasks: [ActivityTaskModel],
    modelContext: ModelContext
) {
    for reminder in reminders {
        // Generate recurring dates for the current recurrence period (weekly, monthly, yearly)
        let generatedDates = generateRecurringDates(for: reminder)
        
        // If no dates are generated, fall back to the reminder's start date
        if generatedDates.isEmpty {
            if !activityTasks.contains(where: { $0.reminder?.id == reminder.id && $0.startTime == reminder.startDate }) {
                print("generating new activity task")
                let newActivityTask = ActivityTaskModel(
                    id: UUID(),
                    name: reminder.text,
                    colorHex: reminder.colorHex,
                    startTime: reminder.startDate,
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
        
        // Process each generated date
        for date in generatedDates {
            print("what is this date: \(date)")
            if !activityTasks.contains(where: { $0.reminder?.id == reminder.id && $0.startTime == date }) {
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
    saveContext(modelContext: modelContext)
}


