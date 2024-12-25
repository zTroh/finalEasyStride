//
//  MainTextView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/21/24.
//

import SwiftUI

/// A customizable text view designed to scale based on user settings and preferences.
struct MainTextView: View {
    // MARK: - Properties
    
    /// The main text to display in the view.
    let title: String
    
    /// Flag to determine whether to display the text in a larger size.
    var bigSize: Bool = false
    
    /// The color of the text. Defaults to white if no color is provided.
    var color: Color?
    
    var body: some View {
        // Scalable text with dynamic sizing and styling
        ScalableTextView(
            bold: true, // Makes the text bold
            text: title, // The content of the text
            baseFontSize: bigSize ? 20 : 10, // Base size depends on `bigSize` flag
            sizeMultiplier: 1.5, // Adjusts the scaling factor
            maxFontSize: bigSize ? 25 : 16 // Limits the maximum size based on `bigSize`
        )
        .foregroundStyle(color ?? Color.white) // Uses provided color or defaults to white
    }
}

#Preview {
    MainTextView(title: "Testing MainTextView", bigSize: true, color: .blue)
}
