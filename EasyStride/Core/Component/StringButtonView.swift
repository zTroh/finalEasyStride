//
//  StringButtonView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/7/24.
//

import SwiftUI

/// A view that displays a string styled as a scalable button.
/// The button adjusts its font size dynamically based on the user's accessibility settings.
struct StringButtonView: View {
    /// The text to display on the button.
    let title: String
    /// The color of the text. Defaults to white if not provided.
    var color: Color?
    
    var body: some View {
        // A scalable text view to ensure accessibility compliance.
        ScalableTextView(
            bold: false, // Determines if the text should be bold.
            text: title, // The string to display.
            baseFontSize: 20, // The base font size for the text.
            sizeMultiplier: 1.5, // Multiplier for scaling the text size.
            maxFontSize: 35 // The maximum allowed font size.
        )
        .foregroundStyle(color ?? Color.white) // Sets the text color, defaulting to white.
    }
}

#Preview {
    // Preview to visualize the StringButtonView in Xcode.
    StringButtonView(title: "testing")
}
