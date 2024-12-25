//
//  ScalableTextView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

//
//  ScalableTextView.swift
//  EasyStride
//
//  Created by [Your Name] on [Today's Date].
//

import SwiftUI

/// A reusable text view component that scales its font size dynamically based on the environment's size category.
struct ScalableTextView: View {
    // MARK: - Properties

    /// Determines whether the text is bold.
    let bold: Bool
    
    /// The text to be displayed.
    let text: String
    
    /// The base font size for the text.
    let baseFontSize: CGFloat
    
    /// The multiplier to adjust the text size dynamically.
    let sizeMultiplier: CGFloat
    
    /// The maximum font size the text can scale to.
    let maxFontSize: CGFloat
    
    // Environment property to access the current size category (for dynamic type support).
    @Environment(\.sizeCategory) var sizeCategory
    
    // MARK: - Computed Property
    /// Adjusts the font size dynamically based on the base size, size multiplier, and environment settings.
    /// Ensures the font size doesn't exceed the specified maximum limit.
    var scaledFontSize: CGFloat {
        let scaled = baseFontSize * sizeMultiplier * UIFontMetrics.default.scaledValue(for: 1.0)
        return min(scaled, maxFontSize)
    }
    
    // MARK: - Body
    var body: some View {
        Text(text) // The text view.
            .fontWeight(bold ? .bold : .regular) // Apply bold weight if `bold` is true.
            .font(.system(size: scaledFontSize)) // Use the dynamically scaled font size.
    }
}

// MARK: - Preview
#Preview {
    ScalableTextView(
        bold: true,                  // Bold text for emphasis.
        text: "Testing",             // The text to display.
        baseFontSize: 20,            // Base font size.
        sizeMultiplier: 1.2,         // Adjust text size dynamically by a multiplier.
        maxFontSize: 25              // Maximum allowable font size.
    )
}
