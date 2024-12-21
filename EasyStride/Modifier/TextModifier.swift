//
//  TextModifier.swift
//  ActivityCalendar
//
//  Created by oldManny on 7/26/24.
//

import SwiftUI
// MARK: - DayTextModifier
/// A custom view modifier that styles a text view for displaying day information.
struct OptionalTextWeight: ViewModifier {
    // MARK: - Properties
    let bold: Bool
    let baseFontSize: CGFloat
    let sizeMultiplier: CGFloat
    let maxFontSize: CGFloat // New: maximum font size limit
    
    @Environment(\.sizeCategory) var sizeCategory
    
    // Adjust the scale of the text based on the preferred text size, but cap it at `maxFontSize`
    var scaledFontSize: CGFloat {
        let scaled = baseFontSize * sizeMultiplier * UIFontMetrics.default.scaledValue(for: 1.0)
        return min(scaled, maxFontSize) // Ensure font size doesn't exceed the max limit
    }
    // MARK: - Body
    /// Applies the modifier to the given content.
    /// - Parameter content: The view to modify.
    /// - Returns: A view with a bold title font, fixed width and height, and rounded corners.
    func body(content: Content) -> some View {
        content
            .font(.system(size: scaledFontSize, weight: bold ? .bold : .regular, design: .rounded))
    }
}
