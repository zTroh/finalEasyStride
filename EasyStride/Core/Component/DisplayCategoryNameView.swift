//
//  DisplayCategoryNameView.swift
//  EasyStride
//
//  Created by Zlanny on 1/18/25.
//

import SwiftUI

struct DisplayCategoryNameView: View {
    // MARK: - Properties
    
    /// The main text to display in the view.
    let title: String
    
    /// The color of the text. Defaults to white if no color is provided.
    var color: Color?
    
    var body: some View {
        // Scalable text with a focus on mid-sized font scaling
        ScalableTextView(
            bold: true, // Makes the text bold
            text: title, // Text content
            baseFontSize: 10, // Base font size for mid-sized text
            sizeMultiplier: 1.5, // Scaling factor for dynamic resizing
            maxFontSize: 15 // Maximum allowable font size
        )
        .foregroundStyle(color ?? Color.white) // Text color; defaults to white if not provided
    }
}

#Preview {
    DisplayCategoryNameView(title: "Testing MidStringView", color: .purple)
}
