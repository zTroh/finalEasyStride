//
//  CalendarExtenstion.swift
//  ActivityCalendar
//
//  Created by oldManny on 7/29/24.
//

import Foundation

// MARK: - Calendar Extension for Date Calculations
/// Extension to the `Calendar` class, providing helper methods for common date calculations.
extension Calendar {
    
    // MARK: - Start of Month Calculation
    /// Calculates the start date of the month for a given date.
    ///
    /// - Parameter date: The `Date` for which the start of the month is calculated.
    /// - Returns: A `Date` representing the first day of the month.
    func startOfMonth(for date: Date) -> Date {
        let components = dateComponents([.year, .month], from: date) // Extract year and month components
        return self.date(from: components)! // Return the date corresponding to the first day of the month
    }
    
    // MARK: - End of Month Calculation
    /// Calculates the end date of the month for a given date.
    ///
    /// - Parameter date: The `Date` for which the end of the month is calculated.
    /// - Returns: A `Date` representing the last day of the month.
    func endOfMonth(for date: Date) -> Date {
        let startOfMonth = self.startOfMonth(for: date) // Get the start date of the month
        return self.date(byAdding: DateComponents(month: 1, day: -1), to: startOfMonth)! // Add one month and subtract one day to get the last day of the month
    }
    
    /// Combines a date (year/month/day) with a time (hour/minute/second) into a single Date.
    /// - Parameters:
    ///   - date: The date providing the year, month, and day.
    ///   - time: The time providing the hour, minute, and second.
    /// - Returns: A Date composed of the provided date and time components, or nil if the composition fails.
    func combine(date: Date, with time: Date) -> Date? {
        let dateParts = dateComponents([.year, .month, .day], from: date)
        let timeParts = dateComponents([.hour, .minute, .second], from: time)

        var combined = DateComponents()
        combined.year = dateParts.year
        combined.month = dateParts.month
        combined.day = dateParts.day
        combined.hour = timeParts.hour
        combined.minute = timeParts.minute
        combined.second = timeParts.second

        return self.date(from: combined)
    }
}
