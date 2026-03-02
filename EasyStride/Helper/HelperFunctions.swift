import SwiftUI
import UIKit
import SwiftData

// Shared generators to avoid per-call allocations
private enum HapticsShared {
    static let notification = UINotificationFeedbackGenerator()
    static let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    static let selection = UISelectionFeedbackGenerator()
}

/// Centralized haptic trigger that reuses generators for lower overhead.
func triggerVibration(for type: VibrationType) {
    switch type {
    case .success:
        // Keep current behavior but avoid per-call allocation
        HapticsShared.selection.selectionChanged()
        HapticsShared.selection.prepare()

        // If you prefer system-like success, you can switch to notification:
        // HapticsShared.notification.notificationOccurred(.success)
        // HapticsShared.notification.prepare()

    case .impactOccurred:
        HapticsShared.mediumImpact.impactOccurred()
        HapticsShared.mediumImpact.prepare()
    }
}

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


/// Cleans up a string by trimming leading/trailing spaces and reducing internal whitespace.
/// - Parameters:
///   - text: The input string to clean.
///   - maxLength: The maximum allowed length of the result.
/// - Returns: A cleaned string with trimmed and limited characters.
func cleanUpSpacing(from text: String, maxLength: Int) -> String {
    // Trim leading/trailing and reduce multiple spaces to single space
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    let cleaned = trimmed.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
    
    // Convert Substring to String explicitly
    return String(cleaned.prefix(maxLength))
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

/// Attempts to save the given model context and shows a reusable alert on failure.
///
/// - Parameters:
///   - context: The SwiftData model context to save.
///   - alert: A binding to the reusable `AppAlert?` used to show the error.
///   - customMessage: Optional extra message to show in the alert.
func attemptSaveContext(
    context: ModelContext,
    onError: ((AppAlert) -> Void)? = nil
) {
    do {
        try context.save()
    } catch {
        print("❌ Save failed: \(error.localizedDescription)")
        let alert = AppAlert(
            title: "Save Failed",
            message: "Something went wrong while saving your data.",
            cancelText: "Okay"
        )
        onError?(alert)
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
func currentWeekdayFullNameIfSelected(_ selectedDays: String) -> String {
    let calendar = Calendar.current
    let today = calendar.component(.weekday, from: Date()) // Sunday = 1, Monday = 2, ..., Saturday = 7
    let todayString = String(today)
    
    // 🔹 Convert the string of selected days into an array of strings (e.g., ["1", "2", "3"])
    let selectedDayArray = selectedDays
        .split(separator: ",")
        .map { $0.trimmingCharacters(in: .whitespaces) }
    
    // 🔹 Check if today's weekday is in the selected list
    guard selectedDayArray.contains(todayString) else {
        return "" // ❌ Today's weekday is not selected
    }
    
    // ✅ Return the full name of today's weekday (e.g., "Wednesday")
    let dateFormatter = DateFormatter()
    dateFormatter.locale = Locale(identifier: "en_US_POSIX")
    return dateFormatter.weekdaySymbols[today - 1] // Index is 0-based, weekday starts at 1
}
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
/// Checks if the last saved date in UserDefaults is the same as today's date.
/// - Parameter key: The UserDefaults key where the date is stored.
/// - Returns: `true` if the saved date is today, otherwise `false`.
func userDefaultsDateIsToday() -> Bool {
    let userDefaults = UserDefaults.standard
    let calendar = Calendar.current
    let currentDate = Date()
    let key = AppConstants.UserDefault.AppStorage.currentDate

    // Retrieve the stored date using the provided key
    if let lastSavedDate = userDefaults.object(forKey: key) as? Date {
        // Compare using calendar's isDate(_:inSameDayAs:)
        return calendar.isDate(lastSavedDate, inSameDayAs: currentDate)
    }

    return false
}

func evaluateCompletionStatus(for tasks: [ActivityTaskModel]) -> Status {
    guard !tasks.isEmpty else { return .none }

    let statuses = tasks.map { $0.isComplete }

    let allCheckmark = statuses.allSatisfy { $0 == .complete }
    let allXmark = statuses.allSatisfy { $0 == .xmardown }

    if allCheckmark {
        return .checked
    } else if allXmark {
        return .xmark
    } else if statuses.contains(.complete) {
        return .neutral
    } else {
        return .none
    }
}
/// Creates and inserts a new `EasyStride` for today based on the given activities.
/// - Parameters:
///   - activities: The list of activity tasks for today.
///   - modelContext: The SwiftData context used for insertion.
///   - updateDayStatus: A closure used to update the current day status in the view model.
 func createNewCurrentDay(
    activities: [ActivityTaskModel],
    modelContext: ModelContext,
    status: Status? = nil,
	categoryId: UUID? = nil,
    updateDayStatus: @escaping (EasyStride) -> Void
) {
    let calendar = Calendar.current
    let now = Date()
    let startOfToday = calendar.startOfDay(for: now)
    
    let computedStatus = status ?? evaluateCompletionStatus(for: activities)
    
    let newDay = EasyStride(
        date: startOfToday,
        dayOfMonth: calendar.component(.day, from: startOfToday),
        status: computedStatus,
        dateMarked: startOfToday,
        stateString: status?.rawValue ?? computedStatus.rawValue
    )
    
    // Update the MainViewModel or other state on the main actor to ensure UI updates
    if Thread.isMainThread {
        updateDayStatus(newDay)
    } else {
        DispatchQueue.main.async {
            updateDayStatus(newDay)
        }
    }
    
    // Insert the new EasyStride into the context and save
    modelContext.insert(newDay)
    attemptSaveContext(context: modelContext)
}

/// Converts a hex string into a Color.
 func resolvedColor(for hex: String) -> Color {
     Color(hex: hex) ?? .gray
}

/// Determines appropriate text color based on background color.
 func textColor(for baseColor: Color) -> Color {
    getTextColor(for: baseColor)
}


/// Determines if a given time has already passed today.
///
/// - Parameter time: The target time (only the hour and minute components are considered).
/// - Returns: `true` if the current time is later than the provided time on the same day, otherwise `false`.
func hasTimePassed(_ time: Date) -> Bool {
    let calendar = Calendar.current
    let now = Date()
    
    // Extract hour and minute components from current time and target time
    let nowComponents = calendar.dateComponents([.hour, .minute], from: now)
    let timeComponents = calendar.dateComponents([.hour, .minute], from: time)
    
    // Rebuild the Date object using only hour and minute (ignores date, seconds)
    if let nowDate = calendar.date(from: nowComponents),
       let targetDate = calendar.date(from: timeComponents) {
        // Compare current time with the target time
        return nowDate > targetDate
    }
    
    // If for some reason conversion failed, default to false (not passed)
    return false
}

func removeNotification(for taskID: UUID) {
    UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [taskID.uuidString])
    UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [taskID.uuidString])
}
/// Returns status color based on task type.
func indicatorColor(activityType:TaskType ) -> Color {
    switch activityType {
        case .reminder: return AppConstants.Colors.reminder
        case .routine: return Color(AppConstants.Colors.checkStatusColor)
        case .today: return Color(AppConstants.Colors.spontaneousColor)
    }
}

