//
//  HeaderTitleView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/21/24.
//

import SwiftUI

/// A view that displays a header title with scalable text, customizable color or gradient, and optional bold styling.
struct HeaderTitleView: View {
    // MARK: - Properties
    
    /// The title text to display.
    let title: String
    
    /// An optional color for the text. If `nil`, a default white color is applied.
    var color: Color? = nil
    
    /// Determines whether the text is bold. Defaults to `false`.
    var bold: Bool? = false
    
    // MARK: - Body
    var body: some View {
        ScalableTextView(
            bold: bold ?? false, // Uses the provided bold value or defaults to `false`.
            text: title, // Displays the provided title text.
            baseFontSize: 20, // Base font size for the text.
            sizeMultiplier: 2.0, // Scales the text size by this multiplier.
            maxFontSize: 25 // Caps the maximum font size.
        )
        .foregroundStyle(
            color.map { AnyShapeStyle($0) } ?? AnyShapeStyle( // Use solid color if provided; otherwise, apply a gradient.
                LinearGradient(
                    gradient: Gradient(colors: [Color.blue, Color.purple]), // Default gradient.
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
        )
    }
}

#Preview {
    HeaderTitleView(title: "Welcome!", color: Color.green, bold: true) // Example usage in a preview.
}
