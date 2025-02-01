//  EasyStrideData.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/18/24.

import SwiftUI

// MARK: - EasyStride Predicates
extension EasyStride {
    /// Predicate to filter `EasyStride` items for the current day.
    static func currentPredicate() -> Predicate<EasyStride> {
        // Get the start and end of the current day.
        let startOfDay = Calendar.current.startOfDay(for: Date.now)
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        
        return #Predicate<EasyStride> { day in
            // Include items with a date between the start and end of the current day.
            day.date >= startOfDay && day.date <= endOfDay
        }
    }
    
    /// Predicate to filter `EasyStride` items for past days.
    static func pastPredicate() -> Predicate<EasyStride> {
        let startOfDay = Calendar.current.startOfDay(for: Date.now)
        
        return #Predicate<EasyStride> { day in
            // Include items with a date earlier than the start of the current day.
            day.date < startOfDay
        }
    }
    
    /// Predicate to fetch all deleted `EasyStride` items.
    static func deletedItemsPredicate() -> Predicate<EasyStride> {
        return #Predicate<EasyStride> { item in
            // Include items marked as deleted.
            item.isDeleted == true
        }
    }
    /// Predicate to fetch all deleted `EasyStride` items.
    static func filterList(monthOffset: Int) -> Predicate<EasyStride> {
        let currentMonthStart = Calendar.current.dateInterval(of: .month, for: Date())?.start ?? Date()
        let date =  Calendar.current.date(byAdding: .month, value: monthOffset, to: currentMonthStart) ?? Date()
        let calendar = Calendar.current
        
        let startOfMonth = calendar.dateInterval(of: .month, for: date)?.start ?? date
        let endOfMonth = calendar.dateInterval(of: .month, for: date)?.end ?? date

        return #Predicate<EasyStride> { item in
            item.date >= startOfMonth && item.date < endOfMonth
            // Include items with a date between the start and end of the current day.

        }
    }
}

extension ActivityTaskModel {
    /// Predicate to filter `EasyStride` items for the current day.
    static func currentPredicate() -> Predicate<ActivityTaskModel> {
        // Get the start and end of the current day.
        let startOfDay = Calendar.current.startOfDay(for: Date.now)
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        
        return #Predicate<ActivityTaskModel> { item in
            // Include items with a date between the start and end of the current day.
            item.startTime >= startOfDay && item.startTime <= endOfDay && !item.isDeleted
        }
    }
    static func returnRoutines(date: Date) -> Predicate<ActivityTaskModel> {
        let calendar = Calendar.current
        let currentWeekday = calendar.component(.weekday, from: date)
        let currentWeekdayString = "\(currentWeekday)" // Convert to string for comparison
        let startOfDay = Calendar.current.startOfDay(for: date)
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        return #Predicate<ActivityTaskModel> { routine in
//            routine.startTime >= startOfMonth && routine.startTime < endOfMonth && !routine.isDeleted && routine.routine != nil
            // Include routines where the current weekday is in `selectedDays` and the routine is not deleted.
            (routine.daysOfWeek?.contains(currentWeekdayString) == true)  && !routine.isDeleted && routine.routine != nil
        }
        
        
    }
    static func returnActivityWithNoTask(date: Date) -> Predicate<ActivityTaskModel> {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay

        return #Predicate<ActivityTaskModel> { routine in
            routine.startTime >= startOfDay &&
            routine.startTime < endOfDay &&
            !routine.isDeleted &&
            routine.routine == nil &&
            routine.reminder == nil
        }
    }

    
    static func returnReminders(date: Date) -> Predicate<ActivityTaskModel> {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        return #Predicate<ActivityTaskModel> { reminder in
            reminder.startTime >= startOfDay && reminder.startTime < endOfDay && !reminder.isDeleted && reminder.reminder != nil
        }
    }
    
    
    static func returnReminderAndRoutines() -> Predicate<ActivityTaskModel> {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: .now)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        let currentWeekdayString = "\(calendar.component(.weekday, from: .now))"
        
        return #Predicate<ActivityTaskModel> { item in
           (item.daysOfWeek?.contains(currentWeekdayString) == true) || (item.startTime >= startOfDay && item.startTime <= endOfDay && item.daysOfWeek == nil && item.reminder != nil) && !item.isDeleted
        }
    }
    /// Predicate to fetch all deleted `EasyStride` items.
    static func returnInComplatedActivityTaskModel() -> Predicate<ActivityTaskModel> {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: .now)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        let currentWeekdayString = "\(calendar.component(.weekday, from: .now))"
        return #Predicate<ActivityTaskModel> { item in
            ((item.daysOfWeek?.contains(currentWeekdayString) == true ) || (item.startTime >= startOfDay && item.startTime <= endOfDay && item.daysOfWeek == nil && item.reminder != nil)) && !item.isCompleteString.contains("complete")
        }
    }
    /// Predicate to fetch all deleted `EasyStride` items.
    static func complatedActivity() -> Predicate<ActivityTaskModel> {
        let startOfDay = Calendar.current.startOfDay(for: Date.now)
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        
        return #Predicate<ActivityTaskModel> { item in
            // Include items with a date between the start and end of the current day.
            (item.startTime >= startOfDay && item.startTime <= endOfDay && !item.isDeleted && item.isCompleteString.contains("complete"))
        }
    }
    
    /// Predicate to fetch all deleted `EasyStride` items.
    static func allComplatedActivitiesList(monthOffset: Int) -> Predicate<ActivityTaskModel> {
        let currentMonthStart = Calendar.current.dateInterval(of: .month, for: Date())?.start ?? Date()
        let date =  Calendar.current.date(byAdding: .month, value: monthOffset, to: currentMonthStart) ?? Date()
        let endOfMonth =  Calendar.current.dateInterval(of: .month, for: date)?.end ?? date

        return #Predicate<ActivityTaskModel> { activity in
            activity.startTime >= date && activity
                .startTime <= endOfMonth && activity.isCompleteString.contains("complete") && !activity.isDeleted
            // Include items with a date between the start and end of the current day.
        }
    }
}

// MARK: - ReminderDataModel Predicates
extension ReminderDataModel {
    /// Predicate to filter `ReminderDataModel` items for the current day.
    static func currentPredicate() -> Predicate<ReminderDataModel> {
        // Get the start and end of the current day.
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        
        return #Predicate<ReminderDataModel> { day in
            // Include items with a date between the start and end of the current day and not marked as deleted.
            day.startDate >= startOfDay && day.startDate <= endOfDay && !day.isDeleted
        }
    }
    
    /// Predicate to filter `ReminderDataModel` items for past days.
    static func pastPredicate() -> Predicate<ReminderDataModel> {
        let startOfDay = Calendar.current.startOfDay(for: Date())
        
        return #Predicate<ReminderDataModel> { day in
            // Include items with a date earlier than the start of the current day and not marked as deleted.
            day.startDate < startOfDay && !day.isDeleted
        }
    }
    /// Predicate to fetch all deleted `ReminderDataModel` items.
    static func deletedItemsPredicate() -> Predicate<ReminderDataModel> {
        return #Predicate<ReminderDataModel> { item in
            // Include items marked as deleted.
            item.isDeleted == true
        }
    }
    
    /// Predicate to fetch all nun deleted `ReminderDataModel` items.
    static func nunDeletedItemsPredicate() -> Predicate<ReminderDataModel> {
        return #Predicate<ReminderDataModel> { item in
            // Include items marked as deleted.
            item.isDeleted != true
        }
    }
}
// MARK: - RoutineDataModel Predicates
extension RoutineDataModel {
    /// Predicate to filter `RoutineDataModel` items for the current day of the week and ensure `isDeleted` is false.
    static func currentDayPredicate() -> Predicate<RoutineDataModel> {
        // Get the current day of the week as an integer (Sunday = 1, ..., Saturday = 7).
        let calendar = Calendar.current
        let currentWeekday = calendar.component(.weekday, from: Date())
        let currentWeekdayString = "\(currentWeekday)" // Convert to string for comparison
        
        return #Predicate<RoutineDataModel> { routine in
            // Include routines where the current weekday is in `selectedDays` and the routine is not deleted.
            routine.selectedDays.contains(currentWeekdayString) && routine.isDeleted == false
        }
    }
    /// Predicate to fetch all deleted `RoutineDataModel` items.
    static func deletedItemsPredicate() -> Predicate<RoutineDataModel> {
        return #Predicate<RoutineDataModel> { routine in
            // Include routines marked as deleted.
            routine.isDeleted == true
        }
    }
    /// Predicate to fetch all nun deleted `RoutineDataModel` items.
    static func nunDeletedItemsPredicate() -> Predicate<RoutineDataModel> {
        return #Predicate<RoutineDataModel> { routine in
            // Include routines marked as deleted.
            routine.isDeleted != true
        }
    }
}
