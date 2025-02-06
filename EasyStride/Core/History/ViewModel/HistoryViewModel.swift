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

