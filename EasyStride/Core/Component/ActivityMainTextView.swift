//
//  MainTextView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/21/24.
//

import SwiftUI

/// A customizable text view designed to scale based on user settings and preferences.
struct ActivityMainTextView: View {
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
            text: title,
			baseFontSize: 11,
            maxFontSize: 20)
        .foregroundStyle(color ?? Color.white) // Uses provided color or defaults to white
    }
}

#Preview {
    ActivityMainTextView(title: "Testing MainTextView", bigSize: true, color: .blue)
}
