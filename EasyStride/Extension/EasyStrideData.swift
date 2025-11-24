//  EasyStrideData.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/18/24.

import SwiftUI

// MARK: - EasyStride Predicates
extension EasyStride {
    // MARK: Sort Descriptors
    static func defaultSort() -> [SortDescriptor<EasyStride>] {
        [SortDescriptor(\.date, order: .reverse)]
    }
    
    static func sortByDateAscending() -> [SortDescriptor<EasyStride>] {
        [SortDescriptor(\.date, order: .forward)]
    }
    
    static func sortByDateDescending() -> [SortDescriptor<EasyStride>] {
        [SortDescriptor(\.date, order: .reverse)]
    }
    
    // MARK: Predicates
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
	static func filterList(monthOffset: Int, categoryId: UUID? = nil) -> Predicate<EasyStride> {
        let currentMonthStart = Calendar.current.dateInterval(of: .month, for: Date())?.start ?? Date()
        let date =  Calendar.current.date(byAdding: .month, value: monthOffset, to: currentMonthStart) ?? Date()
        let calendar = Calendar.current
        
        let startOfMonth = calendar.dateInterval(of: .month, for: date)?.start ?? date
        let endOfMonth = calendar.dateInterval(of: .month, for: date)?.end ?? date
        
        return #Predicate<EasyStride> { item in
            (item.date >= startOfMonth && item.date < endOfMonth) && ((categoryId == nil) || (item.categoryUUIDString == categoryId))
        }
    }
    /// Returns a predicate that fetches EasyStride for the current week, respecting user's selected week start.
    static func currentWeekPredicate(for weekStart: WeekStart, categoryId: UUID? = nil) -> Predicate<EasyStride> {
        let calendar = Calendar.current
        var calendarWithWeekStart = calendar
        calendarWithWeekStart.firstWeekday = (weekStart == .sunday) ? 1 : 2 // Sunday = 1, Monday = 2
        
        let startOfWeek = calendarWithWeekStart.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        let endOfWeek = calendarWithWeekStart.date(byAdding: .day, value: 7, to: startOfWeek)?.addingTimeInterval(-1) ?? startOfWeek
        return #Predicate<EasyStride> { day in
            (day.date >= startOfWeek && day.date <= endOfWeek) && ((categoryId == nil) || (day.categoryUUIDString == categoryId))
        }
    }

}

extension ActivityTaskModel {
    
    static func currentPredicate() -> Predicate<ActivityTaskModel> {
        // Get the start and end of the current day.
        let startOfDay = Calendar.current.startOfDay(for: Date.now)
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        return #Predicate<ActivityTaskModel> { item in
            // Include items with a date between the start and end of the current day.
            item.startDate >= startOfDay && item.startDate <= endOfDay && item.isDeletedString == "notDeleted" && item.regular == false
        }
    }
    /// A predicate that filters ActivityTaskModel instances to include all non-deleted, non-recurring tasks
    /// starting from today (inclusive) and into thefuture.
    ///
    /// This is useful for views or queries that need to display upcoming tasks or events
    /// that have not yet occurred and are not marked as deleted or recurring.
    static func fromTodayOnwardPredicate() -> Predicate<ActivityTaskModel> {
        // Get the start and end of the current day.
        let startOfToday = Calendar.current.startOfDay(for: Date.now)
        return #Predicate<ActivityTaskModel> { item in
            // Step 2: Return all items that:
            // ✅ Start today or in the future
            // ✅ Are not marked as deleted
            // ✅ Are not recurring tasks (regular == false)
            item.startDate >= startOfToday &&
            item.isDeletedString == "notDeleted" &&
            item.regular == false
        }

    }
    /// A predicate that fetches all ActivityTaskModel instances starting from today
    /// through the end of next month, excluding deleted and regular entries.
    static func currentAndNextMonthPredicate() -> Predicate<ActivityTaskModel> {
        let calendar = Calendar.current
        let now = Date()

        // 📅 Get today's date at 00:00 (start of current day)
        let today = calendar.startOfDay(for: now)

        // 🔹 Get the first day of next month at 00:00
        // Step 1: Add one month to today
        // Step 2: Use only the year and month components to build the first day of next month
        let startOfNextMonth = calendar.date(
            from: calendar.dateComponents([.year, .month],
            from: calendar.date(byAdding: .month, value: 1, to: now)!)
        )!

        // 🔹 Get the last second of the current month
        // This is 1 second before the first day of next month
        let endOfCurrentMonth = calendar.date(byAdding: .second, value: -1, to: startOfNextMonth)!

        // 🔹 Get the last day of next month at 23:59:59
        // Step 1: Add one month to startOfNextMonth
        // Step 2: Subtract 1 day to get the final day of next month
        let endOfNextMonth = calendar.date(
            byAdding: DateComponents(month: 1, day: -1),
            to: startOfNextMonth
        )!

        return #Predicate<ActivityTaskModel> { item in
            (
                // ✅ Include tasks whose startDate falls between today and the end of this month
                (item.startDate >= today && item.startDate <= endOfCurrentMonth)

                ||

                // ✅ Include tasks whose startDate falls within the entire next month
                (item.startDate >= startOfNextMonth && item.startDate <= endOfNextMonth)
            )

            &&

            // ✅ Ensure the item is not marked as deleted
            item.isDeletedString == "notDeleted"

            &&

            // ✅ Only include non-regular (spontaneous or reminder) items
            item.regular == false
        }
    }

    
    
    static func allCurrentActivityiesWithSpontaneous() -> Predicate<ActivityTaskModel> {
        // Get the start and end of the current day.
        let startOfDay = Calendar.current.startOfDay(for: Date.now)
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        return #Predicate<ActivityTaskModel> { item in
            // Include items with a date between the start and end of the current day.
            item.startDate >= startOfDay && item.startDate <= endOfDay && item.isDeletedString == "notDeleted"
        }
    }
    static func allCurrentRoutines() -> Predicate<ActivityTaskModel> {
        // Get the start and end of the current day.
        let startOfDay = Calendar.current.startOfDay(for: Date.now)
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        return #Predicate<ActivityTaskModel> { item in
            // Include items with a date between the start and end of the current day.
            item.startDate >= startOfDay && item.startDate <= endOfDay && item.isDeletedString == "notDeleted" && item.regular == false && item.routine != nil
        }
    }
    
    static func returnRoutines(date: Date) -> Predicate<ActivityTaskModel> {
        let calendar = Calendar.current
        let currentWeekday = calendar.component(.weekday, from: date)
        let currentWeekdayString = "\(currentWeekday)" // Convert to string for comparison
        return #Predicate<ActivityTaskModel> { routine in
            (routine.daysOfWeek?.contains(currentWeekdayString) == true)  && routine.isDeletedString == "notDeleted" && routine.routine != nil
        }
    }
    
    static func returnReminders(date: Date) -> Predicate<ActivityTaskModel> {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        return #Predicate<ActivityTaskModel> { reminder in
            reminder.startDate >= startOfDay && reminder.startDate < endOfDay && reminder.isDeletedString == "notDeleted" && reminder.regular == false &&
            reminder.routine == nil
        }
    }
    
    static func returnAllRoutines() -> Predicate<ActivityTaskModel> {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return #Predicate<ActivityTaskModel> { task in
            task.startDate >= today &&
            task.isDeletedString == "notDeleted" && task.regular == false &&
            task.routine != nil
        }
    }
	static func returnAllAvtivity(categoryId: UUID? = nil) -> Predicate<ActivityTaskModel> {
		if let categoryId {
			return #Predicate<ActivityTaskModel> { activity in
				activity.isDeletedString == "notDeleted" &&
				activity.category.flatMap { categories in
		categories.contains(where: { $0.id == categoryId })
	} == true
			}
		}
		return #Predicate<ActivityTaskModel> {
			$0.isDeletedString == "notDeleted"
		}
	}

//    /// Predicate to fetch all deleted `EasyStride` items.
    static func allTodayincomplatedActivities() -> Predicate<ActivityTaskModel> {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: .now)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        return #Predicate<ActivityTaskModel> { item in
            (item.startDate >= startOfDay && item.startDate <= endOfDay && item.isDeletedString == "notDeleted" && item.isCompleteString == false)
        }
    }
    
    static func complatedActivity() -> Predicate<ActivityTaskModel> {
        let startOfDay = Calendar.current.startOfDay(for: Date.now)
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        return #Predicate<ActivityTaskModel> { item in
            // Include items with a date between the start and end of the current day.
            (item.startDate >= startOfDay && item.startDate <= endOfDay && item.isCompleteString == true && item.isDeletedString == "notDeleted")
        }
    }
    
    /// Returns a predicate to fetch all completed and non-deleted activities for a given month.
    /// - Parameter referenceDate: Any date within the target month (e.g., April 1st or April 20th).
    /// - Returns: A predicate used to fetch activities from SwiftData.
    static func allComplatedActivitiesList(referenceDate: Date, categoryId: UUID? = nil) -> Predicate<ActivityTaskModel> {
        let calendar = Calendar.current
        
        // Start of the month (e.g., April 1)
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: referenceDate)) ?? referenceDate
        
        // End of the month (e.g., May 1, but treated as non-inclusive upper bound)
        let endOfMonth = calendar.date(byAdding: DateComponents(month: 1, day: 0), to: startOfMonth) ?? referenceDate
		if let categoryId {
			return #Predicate<ActivityTaskModel> { activity in
				activity.isCompleteString == true &&
				activity.isDeletedString == "notDeleted" &&
				activity.startDate >= startOfMonth &&
				activity.startDate < endOfMonth &&
				activity.category.flatMap { categories in
		categories.contains(where: { $0.id == categoryId })
	} == true
			}
		} else {
			return #Predicate<ActivityTaskModel> { activity in
				activity.isCompleteString == true &&
				activity.isDeletedString == "notDeleted" &&
				activity.startDate >= startOfMonth &&
				activity.startDate < endOfMonth
			}
		}
    }
	
    static func allCategory(for categoryId: UUID) -> Predicate<ActivityTaskModel> {
        return #Predicate<ActivityTaskModel> { activity in
            activity.isDeletedString == "notDeleted" && activity.regular == true &&
            activity.category.flatMap { categories in
                categories.contains(where: { $0.id == categoryId })
            } == true
        }
    }
    static func allCategoryForReminders(for categoryId: UUID) -> Predicate<ActivityTaskModel> {
       return  #Predicate<ActivityTaskModel> { activity in
            activity.isDeletedString == "notDeleted" && activity.regular == false && activity.routine == nil &&
            activity.category.flatMap { categories in
                categories.contains(where: { $0.id == categoryId })
            } == true
        }
    }
    
    static func returnReminders() -> Predicate<ActivityTaskModel> {
        return #Predicate<ActivityTaskModel> { task in
            task.isDeletedString == "notDeleted" &&
			task.isReminder == true
        }
    }

    /// Returns a predicate that fetches activities for the current week based on the user's preferred week start (Sunday or Monday).
    static func returnWeekActivities(for weekStart: WeekStart, categoryId: UUID? = nil) -> Predicate<ActivityTaskModel> {
        let calendar = Calendar.current
        // Adjust the calendar's first weekday
        var adjustedCalendar = calendar
        adjustedCalendar.firstWeekday = (weekStart == .sunday) ? 1 : 2
        
        // Find the start and end dates of the current week
        let now = Date()
        let startOfWeek = adjustedCalendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        let endOfWeek = adjustedCalendar.date(byAdding: .day, value: 7, to: startOfWeek) ?? now
        
        // Handle category filtering
        if let categoryId = categoryId {
            return #Predicate<ActivityTaskModel> { activity in
                activity.startDate >= startOfWeek &&
                activity.startDate < endOfWeek &&
                activity.isDeletedString == "notDeleted" &&
                activity.category.flatMap { categories in
                    categories.contains(where: { $0.id == categoryId })
                } == true
            }
        } else {
            return #Predicate<ActivityTaskModel> { activity in
                activity.startDate >= startOfWeek &&
                activity.startDate < endOfWeek &&
                activity.isDeletedString == "notDeleted"
            }
        }
    }

    static func allCurrentDayDeleted() -> Predicate<ActivityTaskModel> {
        // Get the start and end of the current day.
        let startOfDay = Calendar.current.startOfDay(for: Date.now)
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay
        return #Predicate<ActivityTaskModel> { item in
            // Include items with a date between the start and end of the current day.
            item.startDate >= startOfDay && item.startDate <= endOfDay && item.isDeletedString == "isDeleted"
        }
    }
    
    static func allDeletedReminder() -> Predicate<ActivityTaskModel> {
        return #Predicate<ActivityTaskModel> { item in
            item.isDeletedString == "isDeleted" && item.regular == false && item.isReminder == true
        }
    }
    static func allDeletedSpontaneous() -> Predicate<ActivityTaskModel> {
        return #Predicate<ActivityTaskModel> { item in
            item.isDeletedString == "isDeleted" && item.regular == true
        }
    }
    
}

// MARK: - RoutineDataModel Predicates
extension RoutineDataModel {
    
    static func currentDayPredicate() -> Predicate<RoutineDataModel> {
        let calendar = Calendar.current
        
        // Normalize the current date before building the predicate
        let today = calendar.startOfDay(for: Date())
        let fallbackEndDate = Date(timeIntervalSince1970: 4102444800) // ~2100
        
        let currentWeekdayString = "\(calendar.component(.weekday, from: today))"
        return #Predicate<RoutineDataModel> { routine in
            routine.selectedDays.contains(currentWeekdayString) &&
            routine.isDeletedString == "notDeleted" &&
            (routine.endDate ?? fallbackEndDate) >= today
        }
    }
    /// Predicate to filter `RoutineDataModel` items for past days.
    static func returnAllRoutines(categoryId: UUID? = nil) -> Predicate<RoutineDataModel> {
		if let categoryId = categoryId {
			return #Predicate<RoutineDataModel> { reminder in
				reminder.isDeletedString == "notDeleted" &&
				reminder.category.flatMap { categories in
		categories.contains(where: { $0.id == categoryId })
	} == true
			}
		} else {
			return #Predicate<RoutineDataModel> { reminder in
				reminder.isDeletedString == "notDeleted"
			}
		}

    }
    
    static func allCategory(for categoryId: UUID) -> Predicate<RoutineDataModel> {
        return #Predicate<RoutineDataModel> { routine in
            routine.isDeletedString == "notDeleted" &&
            routine.category.flatMap { categories in
                categories.contains(where: { $0.id == categoryId })
            } == true
        }
    }
    
    static func allDeleted() -> Predicate<RoutineDataModel> {
        return #Predicate<RoutineDataModel> { routine in
            routine.isDeletedString == "isDeleted"
        }
    }
}

extension CategoryModel {
    static func returnAllCategories() -> Predicate<CategoryModel> {
        return #Predicate<CategoryModel> { category in
            category.isDeletedString == "notDeleted"
        }
    }
    /// Predicate to filter `CategoryModel` items for past days.
    static func allDeleted() -> Predicate<CategoryModel> {
        return #Predicate<CategoryModel> { category in
            // Include items with a date earlier than the start of the current day and not marked as deleted.
            category.isDeletedString == "isDeleted"
        }
    }
    
}

