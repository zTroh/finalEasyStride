//
//  DateExtension.swift
//  Calendar
//
//  Created by oldManny on 7/19/24.
//

import Foundation

// MARK: - Date Extensions
/// Extension to enhance the functionality of `Date` with custom date formatting and component extraction methods.
extension Date {
    // Date Formatter for displaying selected date
     var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }

    // Time Formatter for displaying selected time
     var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }

    // MARK: - Formatting Date to Month and Year
    /// Formats the date to display the full month name.
    ///
    /// - Returns: A `String` representing the month (e.g., "January").
    func formatMonthYear() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter.string(from: self)
    }
    
    // MARK: - Getting Month Abbreviation
    /// Retrieves the three-letter abbreviation for the month.
    ///
    /// - Returns: A `String` representing the abbreviated month (e.g., "Jan").
    func getMonthAbbreviation() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = "MMM"
        return dateFormatter.string(from: self)
    }
    
    // MARK: - Formatting Date to Year
    /// Formats the date to display the year in a specific format.
    ///
    /// - Returns: A `String` representing the year (e.g., "2024").
    func formatYear() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = "YYYY"
        return dateFormatter.string(from: self)
    }
    
    // MARK: - Formatting Date to Month and Day
    /// Formats the date to display the month and day.
    ///
    /// - Returns: A `String` representing the month and day (e.g., "Jan 1").
    func formatMonthDay() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = "MMMM d"
        return dateFormatter.string(from: self)
    }
    // MARK: - Formatting Date to Month and Day
    /// Formats the date to display the month and day.
    ///
    /// - Returns: A `String` representing the month and day (e.g., "Jan 1").
    func formatDay() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = "d"
        return dateFormatter.string(from: self)
    }
    // Function to return the month and day as a string
        func monthDayString() -> String {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "MMMM d" // Format to get full month name and day number
            return dateFormatter.string(from: self)
        }
    
    // MARK: - Formatting Date to Month, Day, and Year
    /// Formats the date to display the month, day, and year.
    ///
    /// - Returns: A `String` representing the month, day, and year (e.g., "Jan012024").
    func formatMonthDayYear() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = "MMMddYYYY"
        return dateFormatter.string(from: self)
    }
    
    // MARK: - Formatting Date to Custom Date String
    /// Formats the date to a custom date string in "yyyyMM" format.
    ///
    /// - Returns: A `String` representing the date in "yyyyMM" format.
    func formatDateString() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = "yyyyMM"
        return dateFormatter.string(from: self)
    }
    
    // MARK: - Formatting Date to Hour and Minute
    /// Formats the date to display the time in hours and minutes.
    ///
    /// - Returns: A `String` representing the time in "hh:mm" format.
    func formatHourMinute() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = "hh:mm"
        return dateFormatter.string(from: self)
    }
    // Check if two dates are in the same month and year
    func isSameMonthAndYear(as otherDate: Date) -> Bool {
        let calendar = Calendar.current
        return calendar.component(.month, from: self) == calendar.component(.month, from: otherDate) &&
        calendar.component(.year, from: self) == calendar.component(.year, from: otherDate)
    }
    
    // Check if two dates are the same day
    func isSameDay(as otherDate: Date) -> Bool {
        let calendar = Calendar.current
        return calendar.isDate(self, inSameDayAs: otherDate)
    }
}
