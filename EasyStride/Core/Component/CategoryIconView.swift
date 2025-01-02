//
//  CategoryIconView.swift
//  EasyStride
//
//  Created by Zlanny on 1/2/25.
//

import SwiftUI

struct CategoryIconView: View {
    // MARK: - Properties
    let iconName: String          // Name of the system or custom icon to display
    var color: Color?             // Optional foreground color for the icon

    // MARK: - Body
    var body: some View {
        ScalableImageView(
            imageName: iconName,   // Name of the icon to render
            baseSize: 40,         // Default size for the icon
            sizeMultiplier: 1.0,  // Multiplier to adjust the icon's size
            maxSize: 45           // Maximum allowable size for the icon
        )
        .foregroundStyle(color ?? Color.white) // Use the provided color or default to white
    }
}

#Preview {
    CategoryIconView(iconName: "CategoryIconView")
}
