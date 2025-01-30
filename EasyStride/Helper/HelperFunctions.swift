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
/// Checks if the first date is older than the current date.
/// - Parameters:
///   - firstDate: The date to be checked.
///   - currentDate: The current date for comparison.
func isDateOder(firstDate: Date, currentDate: Date) -> Bool {
    firstDate < Calendar.current.startOfDay(for: currentDate)
}

func seccesVibration(){
    let generator = UISelectionFeedbackGenerator()
    generator.selectionChanged()
}

func shouldDisplayReminder(_ reminder: ReminderDataModel) -> Bool {
    let calendar = Calendar.current
    let today = Date()
    let todayComponents = calendar.dateComponents([.day, .month, .weekday], from: today)
    
    switch reminder.recurrence {
    case .none:
        // No recurrence, show only if the startDate is today
        let isSameDay = calendar.isDate(today, inSameDayAs: reminder.startDate)
        return isSameDay
        
    case .weekly:
        // Check if today is in the recurrenceDays
        guard let weekday = todayComponents.weekday else { return false }
        let recurringDays = reminder.recurrenceDays.split(separator: ",").compactMap { Int($0) }
        return recurringDays.contains(weekday)
        
    case .monthly:
        // Check if today is the same day of the month as the reminder's start date
        let reminderDay = calendar.component(.day, from: reminder.startDate)
        let isSameDayOfMonth = todayComponents.day == reminderDay
        return isSameDayOfMonth
        
    case .yearly:
        // Check if today matches the same month and day as the reminder's start date
        let reminderComponents = calendar.dateComponents([.day, .month], from: reminder.startDate)
        let isSameDayAndMonth = todayComponents.day == reminderComponents.day && todayComponents.month == reminderComponents.month
        
        return isSameDayAndMonth
    }
}

// MARK: - Generate Recurring Dates
func generateRecurringDates(for reminder: ReminderDataModel) -> [Date] {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date()) // Ensure `today` is midnight
    var dates: [Date] = []
    
    // Handle recurrence based on the reminder's recurrence type
    switch reminder.recurrence {
    case .weekly:
        // Validate recurrenceDays
        let weekdays = reminder.recurrenceDays.split(separator: ",").compactMap { Int($0) }
        guard !weekdays.isEmpty else {
            return []
        }
        
        // Generate dates for the current week
        if let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: today)?.start {
            for weekday in weekdays {
                if let recurringDate = calendar.date(bySetting: .weekday, value: weekday, of: startOfWeek) {
                    // Ensure the date is not in the past
                    if recurringDate >= today {
                        dates.append(recurringDate)
                    }
                }
            }
        }
        
    case .monthly:
        // Generate dates for the current month
        let dayOfMonth = calendar.component(.day, from: reminder.startDate)
        if let recurringDate = calendar.date(bySetting: .day, value: dayOfMonth, of: today) {
            // Ensure the date is not in the past
            if recurringDate >= today {
                dates.append(recurringDate)
            }
        }
        
    case .yearly:
        // Generate dates for the current year
        let reminderComponents = calendar.dateComponents([.month, .day], from: reminder.startDate)
        if let recurringDate = calendar.date(from: DateComponents(
            year: calendar.component(.year, from: today),
            month: reminderComponents.month,
            day: reminderComponents.day
        )) {
            // Ensure the date is not in the past
            if recurringDate >= today {
                dates.append(recurringDate)
            }
        }
        
    case .none:
        // No recurrence, use the reminder's start date
        if reminder.startDate >= today {
            dates.append(reminder.startDate)
        }
    }
    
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
