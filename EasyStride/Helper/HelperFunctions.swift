import SwiftUI
import UIKit
import SwiftData

// Function to determine whether the text should be black or white based on the background color brightness
func getTextColor(for backgroundColor: Color) -> Color {
    // Extract RGB components from the SwiftUI Color
    let components = backgroundColor.cgColor?.components ?? [0, 0, 0]
    
    let red = components[0]
    let green = components[1]
    let blue = components[2]
    
    // Perceived luminance formula
    let brightness = (red * 299 + green * 587 + blue * 114) / 1000
    
    // If the brightness is low, use white text, otherwise use black text
    return brightness > 0.5 ? Color.black : Color.white
}

// Function to adjust the font size based on the user's preferred font size
func fontForSizeCategory(_ sizeCategory: ContentSizeCategory) -> Font {
    switch sizeCategory {
    case .extraSmall, .small:
        return .body // Small font
    case .medium:
        return .title3 // Medium size
    case .large, .extraLarge:
        return .title2 // Larger size
    default:
        return .title // Default size for other cases
    }
}
// Get the current day of the week from a date
func getDayOfWeek(from date: Date) -> String {
    let calendar = Calendar.current
    _ = calendar.component(.weekday, from: date) // 1 = Sunday, 2 = Monday, etc.
    
    let dateFormatter = DateFormatter()
    dateFormatter.dateFormat = "EEEE" // "EEEE" gives you the full day name (e.g., "Monday")
    
    // Get the day name from the date
    return dateFormatter.string(from: date)
}
// Function to get time in 12-hour format with AM/PM
func getTime(from date: Date) -> String {
    let dateFormatter = DateFormatter()
    dateFormatter.dateFormat = "h:mm a"  // "h" for 12-hour format, "mm" for minutes, "a" for AM/PM
    return dateFormatter.string(from: date)
}

func getMonthAndYear(from date: Date) -> String {
    let dateFormatter = DateFormatter()
    dateFormatter.dateFormat = "MMMM dd, yyyy"  // "MMMM" for full month name, "yyyy" for year
    return dateFormatter.string(from: date)
}
/// Trigger haptic feedback when the button is tapped
func triggerVibration(for type: VibrationType) {
    switch type {
    case .success:
        seccesVibration()
    case .impactOccurred:
        let generator = UIImpactFeedbackGenerator(style: .medium) // Use `.light`, `.medium`, or `.heavy`
        generator.prepare() // Prepares the generator for immediate feedback
        generator.impactOccurred()
    }
}

/// Cleans up a string by trimming leading and trailing spaces and reducing multiple spaces between words to a single space.
/// - Parameter text: The input string to be cleaned.
/// - Returns: A new string with no extra spaces.
func cleanUpSpacing(from text: String) -> String {
    // Trim leading and trailing spaces
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    
    // Replace multiple spaces between words with a single space
    let cleaned = trimmed.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
    
    return cleaned
}
/// Compares two dates by month and year.
/// - Returns `true` if `firstDate` comes before `secondDate` in terms of month and year.
func isFirstMonthBeforeSecondMonth(_ firstDate: Date, _ secondDate: Date) -> Bool {
    let calendar = Calendar.current
    
    // Extract only the year and month components from both dates.
    let firstComponents = calendar.dateComponents([.year, .month], from: firstDate)
    let secondComponents = calendar.dateComponents([.year, .month], from: secondDate)
    
    // Safely unwrap the components
    if let firstYear = firstComponents.year,
       let secondYear = secondComponents.year,
       let firstMonth = firstComponents.month,
       let secondMonth = secondComponents.month {
        
        // First compare the years
        if firstYear < secondYear {
            return true // ✅ firstDate is from a previous year
        } else if firstYear == secondYear {
            // If the years are the same, compare the months
            return firstMonth < secondMonth // ✅ true if firstDate is from an earlier month in the same year
        }
    }
    
    return false // 🔴 Fallback: either same date, same month, or failed to unwrap
}
/// Checks if the first date is older (earlier) than the second date.
/// - Returns `true` if `firstDate` comes before `secondDate`.
func isDateOlder(_ firstDate: Date, than secondDate: Date) -> Bool {
    return firstDate < secondDate
}
// MARK: - Date Range Check
   /// Checks if the date falls between (or on) the start and end date (inclusive).
   /// - Returns `true` if date is valid and within range; otherwise `false`.
   func checkDatePosition(date: Date, start: Date, end: Date) -> Bool {
       let calendar = Calendar.current
       let test = calendar.startOfDay(for: date)
       let startDay = calendar.startOfDay(for: start)
       let endDay = calendar.startOfDay(for: end)
       
       return test >= startDay && test <= endDay
   }

/// Checks if the first date is older than the current date.
/// - Parameters:
///   - firstDate: The date to be checked.
///   - currentDate: The current date for comparison.
func isDateOder(firstDate: Date) -> Bool {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date())
    return firstDate < Calendar.current.startOfDay(for: today)
}
/// Checks if the first date is the same as the current date.
/// - Parameters:
///   - firstDate: The date to be checked.
///   - currentDate: The current date for comparison.
/// - Returns: `true` if the dates are the same, otherwise `false`.
func isSameDate(firstDate: Date) -> Bool {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date())
   return Calendar.current.isDate(firstDate, inSameDayAs: today)
}
func isCurrentWeekDay(weeks: String) -> Bool {
    // Get the current day of the week as an integer (Sunday = 1, ..., Saturday = 7).
    let calendar = Calendar.current
    let currentWeekday = calendar.component(.weekday, from: Date())
    let currentWeekdayString = "\(currentWeekday)" // Convert to string for comparison
    
    return weeks.contains(currentWeekdayString)
    
}
/// ✅ Checks if two dates are the same (ignoring time)
func areDatesEqual(_ date1: Date, _ date2: Date) -> Bool {
    let calendar = Calendar.current
    return calendar.isDate(date1, inSameDayAs: date2)
}


func seccesVibration(){
    let generator = UISelectionFeedbackGenerator()
    generator.selectionChanged()
}

func shouldDisplayReminder(_ reminder: ReminderDataModel, for date: Date) -> Bool {
    let calendar = Calendar.current
    let dateComponents = calendar.dateComponents([.day, .month, .weekday], from: date)
    
    switch reminder.recurrence {
    case .none:
        return calendar.isDate(date, inSameDayAs: reminder.startDate)

    case .weekly:
        guard let weekday = dateComponents.weekday else { return false }
        let recurringDays = reminder.recurrenceDays.split(separator: ",").compactMap { Int($0) }
        return recurringDays.contains(weekday)
        
    case .monthly:
        let reminderDay = calendar.component(.day, from: reminder.startDate)
        return dateComponents.day == reminderDay
        
    case .yearly:
        let reminderComponents = calendar.dateComponents([.day, .month], from: reminder.startDate)
        return dateComponents.day == reminderComponents.day && dateComponents.month == reminderComponents.month
    }
}


func generateRecurringDates(for reminder: ReminderDataModel) -> [Date] {
//    let calendar = Calendar.current
//    let today = calendar.startOfDay(for: Date()) // Normalize the current date
    var dates: [Date] = []
    
//    switch reminder.recurrence {
//    case .weekly:
//        let weekdays = reminder.recurrenceDays.split(separator: ",").compactMap { Int($0) }
//        guard !weekdays.isEmpty else { return [] }
//        
//        var currentDate = today
//        for _ in 0..<12 {
//            if let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: currentDate)?.start {
//                for weekday in weekdays {
//                    if let recurringDate = calendar.date(bySetting: .weekday, value: weekday, of: startOfWeek), recurringDate >= today {
//                        dates.append(recurringDate)
//                    }
//                }
//            }
//            currentDate = calendar.date(byAdding: .weekOfYear, value: 1, to: currentDate)!
//        }
//
//    case .monthly:
//        let dayOfMonth = calendar.component(.day, from: reminder.startDate)
//        var currentDate = today
//
//        for _ in 0..<12 {
//            if let recurringDate = calendar.date(bySetting: .day, value: dayOfMonth, of: currentDate), recurringDate >= today {
//                dates.append(recurringDate)
//            }
//            currentDate = calendar.date(byAdding: .month, value: 1, to: currentDate)!
//        }
//
//    case .yearly:
//        let reminderComponents = calendar.dateComponents([.month, .day], from: reminder.startDate)
//        for i in 0..<5 {
//            if let recurringDate = calendar.date(from: DateComponents(
//                year: calendar.component(.year, from: today) + i,
//                month: reminderComponents.month,
//                day: reminderComponents.day
//            )), recurringDate >= today {
//                dates.append(recurringDate)
//            }
//        }
//
//    case .none:
//        if reminder.startDate >= today {
//            dates.append(reminder.startDate)
//        }
//    }
    return dates
}



// MARK: - Save Context
func saveContext(modelContext: ModelContext) {
    do {
        try modelContext.save()
    } catch {
        print("Failed to save context: \(error)")
    }
}

func generateRecurrenceDays(from reminder: ReminderDataModel) -> String {
    let calendar = Calendar.current
    
    switch reminder.recurrence {
    case .none:
        // No recurrence, return empty string
        return ""
        
    case .weekly:
        // Get the weekday of the reminder's startDate
        let weekday = calendar.component(.weekday, from: reminder.startDate)
        // Return the weekday as a string
        return String(weekday)
        
    case .monthly:
        // Get the day of the month from the reminder's startDate
        let dayOfMonth = calendar.component(.day, from: reminder.startDate)
        // Return the day as a string
        return String(dayOfMonth)
        
    case .yearly:
        // For yearly recurrence, get the month and day
        let components = calendar.dateComponents([.month, .day], from: reminder.startDate)
        guard let month = components.month, let day = components.day else {
            return ""
        }
        // Return the month and day in "MM,DD" format
        return "\(month),\(day)"
    }
}

enum VibrationType {
    case success
    case impactOccurred
}

func sortedAndFormattedSelectedDays(_ selectedDays: String) -> String {
    let sortedDays = selectedDays
        .split(separator: ",") // Split into array of strings
        .compactMap { Int($0) } // Convert to integers
        .sorted() // Sort in ascending order
        .map { String($0) } // Convert back to strings
    
    return formatSelectedDays(sortedDays) // Convert to readable format
}
/// Checks if today's weekday is included in the selectedDays string.
/// If so, returns the full name of the weekday (e.g., "Monday").
/// Otherwise, returns an empty string.
//func currentWeekdayFullNameIfSelected(_ selectedDays: String) -> String {
//    let calendar = Calendar.current
//    let today = calendar.component(.weekday, from: Date()) // Sunday = 1, Monday = 2, ..., Saturday = 7
//    let todayString = String(today)
//    
//    // 🔹 Convert the string of selected days into an array of strings (e.g., ["1", "2", "3"])
//    let selectedDayArray = selectedDays
//        .split(separator: ",")
//        .map { $0.trimmingCharacters(in: .whitespaces) }
//    
//    // 🔹 Check if today's weekday is in the selected list
//    guard selectedDayArray.contains(todayString) else {
//        return "" // ❌ Today's weekday is not selected
//    }
//
//    // ✅ Return the full name of today's weekday (e.g., "Wednesday")
//    let dateFormatter = DateFormatter()
//    dateFormatter.locale = Locale(identifier: "en_US_POSIX")
//    return dateFormatter.weekdaySymbols[today - 1] // Index is 0-based, weekday starts at 1
//}
/// Returns a string of weekday names based on selectedDays:
/// - If today's weekday is in the list, only return today's name.
/// - Otherwise, return all selected days as full weekday names.
func formattedSelectedWeekdays(_ selectedDays: String) -> String {
    let calendar = Calendar.current
    let todayWeekday = calendar.component(.weekday, from: Date()) // 1 = Sunday

    // Convert string to sorted array of weekday integers
    let selected = selectedDays
        .split(separator: ",")
        .compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
        .sorted()

    // Get full weekday names, ensuring they exist
    guard let weekdaySymbols = DateFormatter().weekdaySymbols else {
        return ""
    }

    // If today is part of selected days, return just today
    if selected.contains(todayWeekday) {
        return weekdaySymbols[todayWeekday - 1]
    }

    // Convert each valid weekday number (1-7) to its full name (e.g., 1 -> "Sunday").
    // Invalid values are safely ignored using compactMap.
    let names: [String] = selected.compactMap { weekday in
        guard weekday >= 1 && weekday <= 7 else { return nil }
        return DateFormatter().weekdaySymbols[weekday - 1]
    }


    return names.joined(separator: ", ")
}


// Helper function to map `[String]` (like ["1", "3"]) to human-readable day names
func formatSelectedDays(_ selectedDays: [String]) -> String {
    selectedDays.compactMap { dayString in
        if let dayInt = Int(dayString), let dayOfWeek = DayOfWeek(rawValue: dayInt) {
            return dayOfWeek.day.capitalized
        }
        return nil
    }
    .joined(separator: ", ") // Combine with a comma
}


/// Returns the next valid date that matches one of the provided `DayOfWeek` values.
/// - Parameters:
///   - validDays: A set of `DayOfWeek` values that represent valid weekdays.
///   - weekStart: Whether the week starts on `.sunday` or `.monday`.
/// - Returns: The current date if it matches a valid day, otherwise the next valid date.
func nextValidWeekday(from validDays: Set<DayOfWeek>, weekStart: WeekStart) -> Date {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date())

    for offset in 0..<7 {
        guard let checkDate = calendar.date(byAdding: .day, value: offset, to: today) else { continue }

        var weekday = calendar.component(.weekday, from: checkDate) // Sunday = 1, Monday = 2, ..., Saturday = 7

        // Adjust weekday if the week starts on Monday
        if weekStart == .monday {
            weekday = weekday == 1 ? 7 : weekday - 1
        }

        if validDays.contains(where: { $0.rawValue == weekday }) {
            return checkDate
        }
    }

    return today // fallback (should never happen if validDays has values)
}

/// Checks if the current day of the week is part of the valid `DayOfWeek` set.
/// - Parameters:
///   - validDays: A set of valid weekdays (e.g., [.monday, .wednesday]).
///   - weekStart: Whether the week starts on `.sunday` or `.monday`.
/// - Returns: `true` if today is one of the valid days, else `false`.
func isTodayInValidDays(_ validDays: Set<DayOfWeek>, weekStart: WeekStart) -> Bool {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date())
    
    var weekday = calendar.component(.weekday, from: today) // Sunday = 1, Monday = 2, ..., Saturday = 7
    
    // Adjust weekday based on weekStart
    if weekStart == .monday {
        weekday = weekday == 1 ? 7 : weekday - 1
    }
    
    return validDays.contains(where: { $0.rawValue == weekday })
}

/// Returns a Set containing today's `DayOfWeek` if it exists in `validDays`.
/// Otherwise, returns an empty Set.
/// - Parameters:
///   - validDays: Set of valid days of the week.
///   - weekStart: Determines if the week starts on Sunday or Monday.
/// - Returns: A set containing only today's `DayOfWeek` if valid, or an empty set.
func filterTodayFromValidDays(_ validDays: Set<DayOfWeek>, weekStart: WeekStart) -> Set<DayOfWeek> {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date())
    
    var weekday = calendar.component(.weekday, from: today) // Sunday = 1, Monday = 2...

    // Adjust if the week starts on Monday
    if weekStart == .monday {
        weekday = (weekday == 1) ? 7 : weekday - 1
    }

    if let todayEnum = DayOfWeek(rawValue: weekday), validDays.contains(todayEnum) {
        return [todayEnum]
    } else {
        return []
    }
}

/// Returns the full day of the week (e.g., "Monday") from a given `Date`.
/// - Parameter date: The `Date` you want to extract the weekday from.
/// - Returns: A `String` representing the name of the weekday.
func dayOfWeek(from date: Date) -> String {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US") // You can change this to the user's locale if needed
    formatter.dateFormat = "EEEE" // Full day name (e.g., "Monday")
    return formatter.string(from: date)
}
