//
//  ScalableTextView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

import SwiftUI

/// A reusable text view component that scales its font size dynamically based on the environment's size category.
struct ScalableTextView: View {
    // MARK: - Properties

    /// Determines whether the text is bold.
    var bold: Bool

    /// The text to be displayed.
    var text: String

    /// The base font size for the text (in points) before Dynamic Type scaling.
    var baseFontSize: CGFloat = 10

    /// The multiplier to adjust the text size prior to Dynamic Type scaling.
	var sizeMultiplier: CGFloat = 1.5

    /// The maximum font size the text can scale to after Dynamic Type scaling.
    var maxFontSize: CGFloat
	var lineLimit: Int?

    // Environment property to access the current size category (for dynamic type support).
    @Environment(\.sizeCategory) private var sizeCategory
    
    // MARK: - Computed Property
    /// Computes the scaled font size by first applying the multiplier to the base size,
    /// then letting UIFontMetrics scale that value for the current Dynamic Type setting,
    /// and finally clamping to the specified maximum.
    private var scaledFontSize: CGFloat {
        // 1) Compute the desired base size before Dynamic Type
        let desired = baseFontSize * sizeMultiplier
        
        // 2) Ask UIFontMetrics to scale that size for the current Dynamic Type category
        let scaled = UIFontMetrics.default.scaledValue(for: desired)
        
        // 3) Clamp to a maximum if requested
        return min(scaled, maxFontSize)
    }
    
    // MARK: - Body
    var body: some View {
        Text(text)
            .font(.system(size: scaledFontSize)) // Use the dynamically scaled font size.
            .fontWeight(bold ? .bold : .regular) // Apply bold weight if `bold` is true.
            .minimumScaleFactor(0.8)              // Allow shrinking a bit if layout is tight.
            .lineLimit(lineLimit)                       // Allow wrapping to multiple lines.
            // Optionally, constrain the range of supported Dynamic Type sizes if needed:
            // .dynamicTypeSize(.small ... .accessibility2)
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 16) {
        ScalableTextView(
            bold: true,
            text: "Testing (bold)",
            baseFontSize: 20,
            sizeMultiplier: 1.2,
            maxFontSize: 25
        )
        
        ScalableTextView(
            bold: false,
            text: "Testing (regular)",
            baseFontSize: 16,
            sizeMultiplier: 1.0,
            maxFontSize: 28
        )
    }
    .padding()
}
