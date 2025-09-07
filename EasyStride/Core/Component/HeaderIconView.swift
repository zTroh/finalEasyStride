//
//  HeaderIconView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

import SwiftUI

/// A reusable view component to display a header icon with scalability and customizable appearance.
struct HeaderIconView: View {
    // MARK: - Properties
    let iconName: String          // Name of the system or custom icon to display
    var color: Color?// Optional foreground color for the icon
    var  backGround: Bool = true

    // MARK: - Body
    var body: some View {
        if #available(iOS 20.0, *) { // iOS 2026+
            ScalableImageView(
                imageName: iconName,
                baseSize: 30,
                sizeMultiplier: 1.0,
                maxSize: 35
            )
            .foregroundStyle(color ?? Color.white)
            
        } else {
            ScalableImageView(
                imageName: iconName,
                baseSize: 30,
                sizeMultiplier: 1.0,
                maxSize: 35
            )
            .foregroundStyle(color ?? Color.white)
            .padding(5)
            .background {
                if backGround {
                    Circle().fill(.ultraThinMaterial)
                } else {
                    Circle().fill(Color.clear)
                }
            }
        }
    }
}

// MARK: - Preview
#Preview {
    HeaderIconView(iconName: "testing") // Test the view with a sample icon name
}
