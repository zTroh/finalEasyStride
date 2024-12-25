//
//  SecondaryMessageView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/7/24.
//

//
//  SecondaryMessageView.swift
//  EasyStride
//
//  Created by [Your Name] on [Today's Date].
//

import SwiftUI

/// A reusable text view component designed for displaying secondary messages with dynamic scaling.
struct SecondaryMessageView: View {
    // MARK: - Properties
    
    /// The message text to be displayed.
    let message: String
    
    /// The color of the message text. Defaults to white if not provided.
    var color: Color?
    
    // MARK: - Body
    var body: some View {
        ScalableTextView(
            bold: true,                    // Display text in bold for emphasis.
            text: message,                 // The message to display.
            baseFontSize: 25,              // Base font size for the text.
            sizeMultiplier: 0.8,           // Adjust text size dynamically by this multiplier.
            maxFontSize: 35                // Maximum allowable font size.
        )
        .foregroundStyle(color ?? Color.white) // Apply the provided color or default to white.
    }
}

// MARK: - Preview
#Preview {
    SecondaryMessageView(
        message: "Second message",    // Example message for preview.
        color: .blue                  // Example color for the text.
    )
}
