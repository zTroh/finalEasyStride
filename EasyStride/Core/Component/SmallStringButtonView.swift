//
//  SmallStringButtonView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//


import SwiftUI

/// A reusable view component for displaying a small string button with scalable text.
struct SmallStringButtonView: View {
    // MARK: - Properties
    
    /// The text to display on the button.
    let title: String
    
    /// The optional color for the text. Defaults to white if not provided.
    var color: Color?
    
    // MARK: - Body
    var body: some View {
        ScalableTextView(
            bold: true,              // Indicates the text should be bold.
            text: title,             // The title to display.
            baseFontSize: 15,        // The base font size for the text.
            sizeMultiplier: 1.5,     // Multiplier to adjust text size based on the environment.
            maxFontSize: 16          // The maximum font size the text can scale to.
        )
//        .foregroundStyle(color ?? Color.white) // Apply the specified or default color.
    }
}

// MARK: - Preview
#Preview {
    SmallStringButtonView(title: "testing") // Example usage of the view in the preview.
}
