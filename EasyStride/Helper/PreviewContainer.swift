//
//  PreviewContainer.swift
//  EasyStride
//
//  Created by Zlanny on 4/16/25.
//

import SwiftData
import SwiftUI

/// Preview container generator for all main models used in the app
struct PreviewContainer {
    @MainActor static func withSampleData() -> ModelContainer {
        do {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: 
                                                ActivityTaskModel.self,
                                               CategoryModel.self,
                                               EasyStride.self,
                                               ReminderDataModel.self,
                                               RoutineDataModel.self
                                               , configurations: config)

            let context = container.mainContext

            // MARK: - Create Sample Category
            let category = CategoryModel(name: "Health", colorHex: "#00FF00")
            context.insert(category)

            // MARK: - Create Sample Routine
            let routine = RoutineDataModel(
                id: UUID(),
                startDate: Date(),
                statusString: "pending",
                title: "Morning Yoga",
                selectedDays: "2,4,6",
                icon: "figure.yoga",
                colorHex: "#FFAA00",
                endDate: Calendar.current.date(byAdding: .day, value: 30, to: Date()),
                category: [category],
                notes: "30-minute session"
            )
            context.insert(routine)

            // MARK: - Create Sample Reminder
            let reminder = ReminderDataModel(
                id: UUID(),
                startDate: Date(),
                text: "Take vitamins",
                status: .pending,
                statusString: "pending",
                colorHex: "#0000FF",
                icon: "pills",
                category: [category],
                notes: "After breakfast"
            )
            context.insert(reminder)

            // MARK: - Create Sample Activity Task
            let activity = ActivityTaskModel(
                id: UUID(),
                name: "Push-ups",
                colorHex: "#FF0000",
                startDate: Date(),
                startTime: Date(),
                taskType: .routine,
                notes: "50 reps",
                isComplete: .pending,
                isCompleteString: false,
                regular: false,
                endDate: Calendar.current.date(byAdding: .day, value: 1, to: Date()),
                category: [category]
            )
            activity.routine = routine
            activity.reminder = reminder
            context.insert(activity)

            // MARK: - Create Sample EasyStride Day
            let day = EasyStride(
                date: Date(),
                dayOfMonth: Calendar.current.component(.day, from: Date()),
                status: .neutral,
                dateMarked: Date()
            )
            context.insert(day)

            return container
        } catch {
            fatalError("❌ Failed to create preview ModelContainer: \(error)")
        }
    }
}
