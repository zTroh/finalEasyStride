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
    var color: Color?             // Optional foreground color for the icon

    // MARK: - Body
    var body: some View {
        ScalableImageView(
            imageName: iconName,   // Name of the icon to render
            baseSize: 30,         // Default size for the icon
            sizeMultiplier: 1.0,  // Multiplier to adjust the icon's size
            maxSize: 35           // Maximum allowable size for the icon
        )
        .foregroundStyle(color ?? Color.white)
        .padding(5)
        .background(.ultraThinMaterial )
        .clipShape(Circle())
    }
}

// MARK: - Preview
#Preview {
    HeaderIconView(iconName: "testing") // Test the view with a sample icon name
}
