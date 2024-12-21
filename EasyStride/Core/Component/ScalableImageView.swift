//
//  ScalableImageView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

import SwiftUI

struct ScalableImageView: View {
    let imageName: String
    let baseSize: CGFloat
    let sizeMultiplier: CGFloat
    let maxSize: CGFloat // New: maximum size limit
    
    @Environment(\.sizeCategory) var sizeCategory
    
    // Adjust the scale of the image based on the preferred text size, but cap it at `maxSize`
    var scaledSize: CGFloat {
        let scaled = baseSize * sizeMultiplier * UIFontMetrics.default.scaledValue(for: 1.0)
        return min(scaled, maxSize) // Ensure size doesn't exceed the max limit
    }
    
    var body: some View {
        Image(systemName: imageName)
            .resizable()
            .scaledToFit()
            .frame(width: scaledSize, height: scaledSize)
    }
}

#Preview {
    ScalableImageView(imageName: "testing", baseSize: 20, sizeMultiplier: 20, maxSize: 20)
}
