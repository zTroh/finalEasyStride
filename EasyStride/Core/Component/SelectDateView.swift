//
//  SelectDateView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/21/24.
//

//
//  SelectDateView.swift
//  EasyStride
//
//  Created by [Your Name] on [Today's Date].
//

import SwiftUI

/// A view for selecting a date, including a label and an icon for better user interaction.
struct SelectDateView: View {
    // MARK: - Properties

    /// Observes the user's preferred font size to adjust the UI dynamically.
    @Environment(\.sizeCategory) var sizeCategory

    /// A binding to the selected date.
    @Binding var selectedDate: Date
    var color: Color?
    // MARK: - Body
    var body: some View {
        HStack {
            // Icon representing the date selection feature
            SettingSectionIconView(iconName: "calendar.badge.clock", color: color)

            // Text label for the date picker
            MidStringView(title: "Date",color: color)
            
            Spacer() // Spacer for layout adjustment
            
            // Date picker to select a date
            DatePicker(
                "Date", // Accessibility label
                selection: $selectedDate, // Bind to the selected date
                displayedComponents: .date // Show only the date (no time)
            )
            .labelsHidden() // Hide the label to save space
            .font(fontForSizeCategory(sizeCategory)) // Adjust font size based on user preferences
        }
        .padding() // Add padding for consistent spacing
    }

    // MARK: - Helper Methods

    /// Dynamically adjusts the font size based on the user's preferred size category.
    /// - Parameter sizeCategory: The user's preferred size category.
    /// - Returns: A font size appropriate for the size category.
    private func fontForSizeCategory(_ sizeCategory: ContentSizeCategory) -> Font {
        switch sizeCategory {
        case .accessibilityExtraExtraExtraLarge:
            return .title
        case .accessibilityExtraExtraLarge:
            return .headline
        case .accessibilityExtraLarge:
            return .subheadline
        default:
            return .body
        }
    }
}

// MARK: - Preview
#Preview {
    SelectDateView(selectedDate: .constant(Date())) // Example with a default date
}
