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


// MARK: - Synchronize Activity Tasks with Routines
@MainActor
func synchronizeActivityTasks(
    routines: [RoutineDataModel],
    activityTasks: [ActivityTaskModel],
    modelContext: ModelContext
) {
    //    let fakeNow = Calendar.current.date(from: DateComponents(year: 2025, month: 4, day: 13))!
    
    for routine in routines {
        // Check if an ActivityTaskModel with the same routine ID already exists
        if !activityTasks.contains(where: { $0.routine?.id == routine.id  }) {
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

