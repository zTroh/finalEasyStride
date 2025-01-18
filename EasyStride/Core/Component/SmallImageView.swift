//
//  SmallImageView.swift
//  EasyStride
//
//  Created by Zlanny on 1/17/25.
//

import SwiftUI

struct SmallImageView: View {
    let iconName: String
    var color: Color?
    var body: some View {
            ScalableImageView(imageName: iconName, baseSize: 20, sizeMultiplier: 0.8, maxSize: 20)
            .foregroundStyle(color ?? Color.white)
    }
}

#Preview {
    SmallImageView(
        iconName: "Example Text", // Example text for the preview
        color: .blue // Sets the text color to blue
    )
}
