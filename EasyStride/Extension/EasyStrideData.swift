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
    /// Predicate to fetch all deleted `EasyStride` items.
    static func filterList(monthOffset: Int) -> Predicate<EasyStride> {
        let currentMonthStart = Calendar.current.dateInterval(of: .month, for: Date())?.start ?? Date()
        let date =  Calendar.current.date(byAdding: .month, value: monthOffset, to: currentMonthStart) ?? Date()
        let calendar = Calendar.current
        
        let startOfMonth = calendar.dateInterval(of: .month, for: date)?.start ?? date
        let endOfMonth = calendar.dateInterval(of: .month, for: date)?.end ?? date
        
        return #Predicate<EasyStride> { item in
            item.date >= startOfMonth && item.date < endOfMonth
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
            item.startDate >= startOfDay && item.startDate <= endOfDay && !item.isDeleted && item.regular == false
        }
    }
    
    static func returnRoutines(date: Date) -> Predicate<ActivityTaskModel> {
        let calendar = Calendar.current
        let currentWeekday = calendar.component(.weekday, from: date)
        let currentWeekdayString = "\(currentWeekday)" // Convert to string for comparison
        
        //        let startOfDay = Calendar.current.startOfDay(for: date)
        //        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        return #Predicate<ActivityTaskModel> { routine in
            //            routine.startTime >= startOfMonth && routine.startTime < endOfMonth && !routine.isDeleted && routine.routine != nil
            // Include routines where the current weekday is in `selectedDays` and the routine is not deleted.
            (routine.daysOfWeek?.contains(currentWeekdayString) == true)  && !routine.isDeleted && routine.routine != nil
        }
        
    }
    static func regular(date: Date) -> Predicate<ActivityTaskModel> {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        
        return #Predicate<ActivityTaskModel> { activity in
            activity.startTime >= startOfDay &&
            activity.startTime < endOfDay &&
            !activity.isDeleted && activity.regular == true
        }
    }
    
    static func returnReminders(date: Date) -> Predicate<ActivityTaskModel> {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        return #Predicate<ActivityTaskModel> { reminder in
            reminder.startDate >= startOfDay && reminder.startDate < endOfDay && !reminder.isDeleted && reminder.reminder != nil
        }
    }
    static func returnAllReminders() -> Predicate<ActivityTaskModel> {
        return #Predicate<ActivityTaskModel> { reminder in
           reminder.reminder != nil && reminder.regular == false
        }
    }
    static func returnAllRoutines() -> Predicate<ActivityTaskModel> {
        return #Predicate<ActivityTaskModel> { reminder in
            reminder.routine != nil && reminder.regular == false
        }
    }
    
    static func returnReminderAndRoutines() -> Predicate<ActivityTaskModel> {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: .now)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        let currentWeekdayString = "\(calendar.component(.weekday, from: .now))"
        
        return #Predicate<ActivityTaskModel> { item in
            ((item.daysOfWeek?.contains(currentWeekdayString) == true) || (item.startTime >= startOfDay && item.startTime <= endOfDay && item.daysOfWeek == nil && item.reminder != nil))  && item.isDeleted == false && item.regular == false
        }
    }
    
    /// Predicate to fetch all deleted `EasyStride` items.
    static func returnInComplatedActivityTaskModel() -> Predicate<ActivityTaskModel> {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: .now)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        return #Predicate<ActivityTaskModel> { item in
            (item.startDate >= startOfDay && item.startDate <= endOfDay && item.isDeleted == false && item.isCompleteString == false)
        }
    }
    /// Predicate to fetch all deleted `EasyStride` items.
    static func complatedActivity() -> Predicate<ActivityTaskModel> {
        let startOfDay = Calendar.current.startOfDay(for: Date.now)
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        
        return #Predicate<ActivityTaskModel> { item in
            // Include items with a date between the start and end of the current day.
            (item.startDate >= startOfDay && item.startDate <= endOfDay && item.isDeleted == false && item.isCompleteString == true)
        }
    }
    
//    /// Predicate to fetch all deleted `EasyStride` items.
//    static func allComplatedActivitiesList(monthOffset: Int) -> Predicate<ActivityTaskModel> {
//        let currentMonthStart = Calendar.current.dateInterval(of: .month, for: Date())?.start ?? Date()
//        let date =  Calendar.current.date(byAdding: .month, value: monthOffset, to: currentMonthStart) ?? Date()
//        let endOfMonth =  Calendar.current.dateInterval(of: .month, for: date)?.end ?? date
//        
//        return #Predicate<ActivityTaskModel> { activity in
//            activity.startTime >= date && activity
//                .startTime <= endOfMonth && activity.isCompleteString == true && !activity.isDeleted
//        }
//    }


    /// Returns a predicate to fetch all completed and non-deleted activities for a given month.
    /// - Parameter referenceDate: Any date within the target month (e.g., April 1st or April 20th).
    /// - Returns: A predicate used to fetch activities from SwiftData.
    static func allComplatedActivitiesList(referenceDate: Date) -> Predicate<ActivityTaskModel> {
        let calendar = Calendar.current

        // Start of the month (e.g., April 1)
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: referenceDate)) ?? referenceDate

        // End of the month (e.g., May 1, but treated as non-inclusive upper bound)
        let endOfMonth = calendar.date(byAdding: DateComponents(month: 1, day: 0), to: startOfMonth) ?? referenceDate

        return #Predicate<ActivityTaskModel> { activity in
            activity.isCompleteString == true &&
            activity.isDeleted == false &&
            activity.startDate >= startOfMonth &&
            activity.startDate < endOfMonth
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

//    /// ✅ Filters routines where:
//    /// - The current weekday is in `selectedDays`
//    /// - The routine is not deleted
//    /// - The routine's endDate is today or later (or distantFuture if nil)
//    static func currentDayPredicate() -> Predicate<RoutineDataModel> {
//        let calendar = Calendar.current
//        let currentWeekday = calendar.component(.weekday, from: Date())
//        let currentWeekdayString = "\(currentWeekday)"
//        let today = Date()
//        let fallbackEndDate = Date(timeIntervalSince1970: 4102444800) // Equivalent to Date.distantFuture (~2100)
//
//        return #Predicate<RoutineDataModel> { routine in
//            routine.selectedDays.contains(currentWeekdayString) &&
//            routine.isDeleted == false &&
//            (routine.endDate ?? fallbackEndDate) >= today
//        }
//    }
    static func currentDayPredicate() -> Predicate<RoutineDataModel> {
        let calendar = Calendar.current

        // Normalize the current date before building the predicate
        let today = calendar.startOfDay(for: Date())
        let fallbackEndDate = Date(timeIntervalSince1970: 4102444800) // ~2100

        let currentWeekdayString = "\(calendar.component(.weekday, from: today))"

        return #Predicate<RoutineDataModel> { routine in
            routine.selectedDays.contains(currentWeekdayString) &&
            routine.isDeleted == false &&
            (routine.endDate ?? fallbackEndDate) >= today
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
