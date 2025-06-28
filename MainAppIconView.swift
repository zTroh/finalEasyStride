//
//  MainAppIconView.swift
//  EasyStride
//
//  Created by Zlanny on 6/15/25.
//

import SwiftUI

struct MainAppIconView: View {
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
    }
}

#Preview {
    MainAppIconView(iconName: "testing")
}
