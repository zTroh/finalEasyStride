//
//  HeaderIconGradientView.swift
//  EasyStride
//
//  Created by Zlanny on 6/16/25.
//

import SwiftUI

struct HeaderIconGradientView: View {
    // MARK: - Properties
    
    /// The title text to display.
    let iconName: String
    // MARK: - Body
    var body: some View {
        if #available(iOS 26.0, *) {
            ScalableImageView(
                imageName: iconName,   // Name of the icon to render
                baseSize: 30,         // Default size for the icon
                sizeMultiplier: 1.0,  // Multiplier to adjust the icon's size
                maxSize: 35           // Maximum allowable size for the icon
            )
            .padding(5)
        } else {
            ScalableImageView(
                imageName: iconName,   // Name of the icon to render
                baseSize: 30,         // Default size for the icon
                sizeMultiplier: 1.0,  // Multiplier to adjust the icon's size
                maxSize: 35           // Maximum allowable size for the icon
            )
            .padding(5)
            .background(.ultraThinMaterial )
            .clipShape(Circle())
            .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.blue, Color.purple]), // Default gradient.
                        startPoint: .leading,
                        endPoint: .trailing
                    )
            )
        }
    }
}

#Preview {
    HeaderIconGradientView(iconName: "true")
}
