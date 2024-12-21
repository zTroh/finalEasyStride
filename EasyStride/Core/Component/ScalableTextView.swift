//
//  ScalableTextView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

import SwiftUI

struct ScalableTextView: View {
    let bold: Bool
    let text: String
    let baseFontSize: CGFloat
    let sizeMultiplier: CGFloat
    let maxFontSize: CGFloat // New: maximum font size limit
    
    @Environment(\.sizeCategory) var sizeCategory
    
    // Adjust the scale of the text based on the preferred text size, but cap it at `maxFontSize`
    var scaledFontSize: CGFloat {
        let scaled = baseFontSize * sizeMultiplier * UIFontMetrics.default.scaledValue(for: 1.0)
        return min(scaled, maxFontSize) // Ensure font size doesn't exceed the max limit
    }
    
    var body: some View {
        Text(text)
            .optionalTextWeight(bold: bold, baseFontSize: baseFontSize, sizeMultiplier: sizeMultiplier, maxFontSize: maxFontSize)
        
    }
}

#Preview {
    ScalableTextView(bold: true, text: "texting", baseFontSize: 20, sizeMultiplier: 20, maxFontSize: 20)
}
