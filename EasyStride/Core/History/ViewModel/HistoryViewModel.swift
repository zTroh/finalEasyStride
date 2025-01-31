//
//  HistoryViewModel.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/29/24.
//

import SwiftUI
import SwiftData

//
//@Observable class HistoryViewModel {
//    var isWeeklyView = true // Toggle between weekly and monthly views
//    var selectedDay: EasyStride? // Track the selected day using DayModel
//    var weekStart: WeekStart = .sunday // Track the start of the week (Sunday or Monday)
//    var currentWeekOffset: Int = 0 // Track current week offset
//    var currentMonthOffset: Int = 0 // Track current month offset
//    let calendar = Calendar.current
//    
//    
//    func headerTitle(navPage: CalendarNagivationPage) -> String {
//        let dateFormatter = DateFormatter()
//        dateFormatter.dateStyle = .medium
//        
//        if navPage == .week {
//            let startOfWeek = getStartOfWeek(weekOffset: currentWeekOffset)
//            return "\(dateFormatter.string(from: startOfWeek))"
//        } else {
//            let startOfMonth = getStartOfMonth(monthOffset: currentMonthOffset)
//            dateFormatter.dateFormat = "MMMM yyyy"
//            return dateFormatter.string(from: startOfMonth)
//        }
//    }
//    
//    func headerTitleDate() -> Date {
//        return getStartOfWeek(weekOffset: currentWeekOffset)
//    }
//    
//    // Helper function to get the start of the week for weekly view
//    func getStartOfWeek(weekOffset: Int) -> Date {
//        var startOfCurrentWeek: Date?
//        if weekStart == .sunday {
//            // Get the Sunday start of the week
//            startOfCurrentWeek = calendar.dateInterval(of: .weekOfYear, for: Date())?.start
//        } else {
//            // Set calendar's firstWeekday to Monday for correct week calculation
//            var modifiedCalendar = calendar
//            modifiedCalendar.firstWeekday = 2 // Monday
//            startOfCurrentWeek = modifiedCalendar.dateInterval(of: .weekOfYear, for: Date())?.start
//        }
//        // Apply the weekOffset to get the start of the desired week
//        return calendar.date(byAdding: .weekOfYear, value: weekOffset, to: startOfCurrentWeek ?? Date()) ?? Date()
//    }
//    
//    // Helper function to get the start of the current month for monthly view
//    func getStartOfMonth(monthOffset: Int) -> Date {
//        let currentMonthStart = calendar.dateInterval(of: .month, for: Date())?.start ?? Date()
//        return calendar.date(byAdding: .month, value: monthOffset, to: currentMonthStart) ?? Date()
//    }
//}
// MARK: - WeekStart Enum


@Observable class HistoryViewModel {
    var isWeeklyView = true
    var selectedDay: EasyStride?
    var weekStart: WeekStart = .sunday
    var currentWeekOffset: Int = 0
    var currentMonthOffset: Int = 0
    let calendar = Calendar.current

    // Caching system
    private var remindersCache: [String: [ReminderDataModel]] = [:] // Cache for reminders
    private var activitiesCache: [String: [ActivityTaskModel]] = [:] // Cache for activities

    func headerTitle(navPage: CalendarNagivationPage) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium

        if navPage == .week {
            let startOfWeek = getStartOfWeek(weekOffset: currentWeekOffset)
            return "\(dateFormatter.string(from: startOfWeek))"
        } else {
            let startOfMonth = getStartOfMonth(monthOffset: currentMonthOffset)
            dateFormatter.dateFormat = "MMMM yyyy"
            return dateFormatter.string(from: startOfMonth)
        }
    }

    func headerTitleDate() -> Date {
        return getStartOfWeek(weekOffset: currentWeekOffset)
    }

    // Fetch reminders, checking the cache first
    func getReminders(for date: Date, modelContext: ModelContext) -> [ReminderDataModel] {
        let key = cacheKey(for: date)
        if let cachedReminders = remindersCache[key] {
            return cachedReminders
        } else {
            let fetchedReminders = fetchReminders(for: date, modelContext: modelContext)
            remindersCache[key] = fetchedReminders // Cache the result
            return fetchedReminders
        }
    }

    // Fetch activities, checking the cache first
    func getActivities(for date: Date, modelContext: ModelContext) -> [ActivityTaskModel] {
        let key = cacheKey(for: date)
        if let cachedActivities = activitiesCache[key] {
            return cachedActivities
        } else {
            let fetchedActivities = fetchActivities(for: date, modelContext: modelContext)
            activitiesCache[key] = fetchedActivities // Cache the result
            return fetchedActivities
        }
    }

    // Helper function to generate a unique cache key for a given date
    private func cacheKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM" // Caches by month and year
        return formatter.string(from: date)
    }

    // Fetch reminders from SwiftData
    private func fetchReminders(for date: Date, modelContext: ModelContext) -> [ReminderDataModel] {
        let startOfMonth = calendar.startOfMonth(for: date)
        let endOfMonth = calendar.endOfMonth(for: date)
        
        let predicate = #Predicate<ReminderDataModel> { reminder in
            reminder.startDate >= startOfMonth && reminder.startDate <= endOfMonth
        }

        do {
            let reminders = try modelContext.fetch(FetchDescriptor<ReminderDataModel>(predicate: predicate))
            return reminders
        } catch {
            print("Error fetching reminders: \(error.localizedDescription)")
            return []
        }
    }

    // Fetch activities from SwiftData
    private func fetchActivities(for date: Date, modelContext: ModelContext) -> [ActivityTaskModel] {
        let startOfMonth = calendar.startOfMonth(for: date)
        let endOfMonth = calendar.endOfMonth(for: date)
        
        let predicate = #Predicate<ActivityTaskModel> { activity in
            activity.startTime >= startOfMonth && activity.startTime <= endOfMonth
        }

        do {
            let activities = try modelContext.fetch(FetchDescriptor<ActivityTaskModel>(predicate: predicate))
            return activities
        } catch {
            print("Error fetching activities: \(error.localizedDescription)")
            return []
        }
    }

    // Clear cache when the user navigates far into the future or past
    func clearCache() {
        remindersCache.removeAll()
        activitiesCache.removeAll()
    }

    // Helper function to get the start of the week for weekly view
    func getStartOfWeek(weekOffset: Int) -> Date {
        var startOfCurrentWeek: Date?
        if weekStart == .sunday {
            startOfCurrentWeek = calendar.dateInterval(of: .weekOfYear, for: Date())?.start
        } else {
            var modifiedCalendar = calendar
            modifiedCalendar.firstWeekday = 2 // Monday
            startOfCurrentWeek = modifiedCalendar.dateInterval(of: .weekOfYear, for: Date())?.start
        }
        return calendar.date(byAdding: .weekOfYear, value: weekOffset, to: startOfCurrentWeek ?? Date()) ?? Date()
    }

    // Helper function to get the start of the current month for monthly view
    func getStartOfMonth(monthOffset: Int) -> Date {
        let currentMonthStart = calendar.dateInterval(of: .month, for: Date())?.start ?? Date()
        return calendar.date(byAdding: .month, value: monthOffset, to: currentMonthStart) ?? Date()
    }
}


enum WeekStart: String, CaseIterable {
    case sunday = "Sunday"
    case monday = "Monday"
}

