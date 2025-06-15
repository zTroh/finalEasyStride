//
//  CategoryTitleView.swift
//  EasyStride
//
//  Created by Zlanny on 1/2/25.
//

import SwiftUI

struct CategoryTitleView: View {
    // MARK: - Properties
    
    /// The title text to display.
    let title: String
    
    /// An optional color for the text. If `nil`, a default white color is applied.
    var color: Color? = nil
    
    // MARK: - Body
    var body: some View {
        ScalableTextView(
            bold: true, // Uses the provided bold value or defaults to `false`.
            text: title, // Displays the provided title text.
            baseFontSize: 10, // Base font size for the text.
            sizeMultiplier: 2.0, // Scales the text size by this multiplier.
            maxFontSize: 16 // Caps the maximum font size.
        )
        .lineLimit(1)
        .foregroundStyle(color ?? Color.white)
    }
}

#Preview {
    CategoryTitleView(title: "CategoryTitleView")
}
