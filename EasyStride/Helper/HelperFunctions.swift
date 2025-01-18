//
//  HelperFunctions.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/11/24.
//

import SwiftUI
import UIKit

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
private func isDateOder(firstDate: Date, currentDate: Date) -> Bool {
    firstDate < Calendar.current.startOfDay(for: currentDate)
 }

func seccesVibration(){
    let generator = UISelectionFeedbackGenerator()
    generator.selectionChanged()
}

enum VibrationType {
    case success
    case impactOccurred
}
