//
//  SubHeaderIconView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/7/24.
//


import SwiftUI

/// A view designed to display a scalable icon for subheader sections.
/// The icon's size adapts to the user's accessibility settings.
struct SubHeaderIconView: View {
    /// The system name of the icon to display.
    let iconName: String
    /// The color of the icon. Defaults to white if not provided.
    var color: Color?
    
    var body: some View {
        // A scalable image view to ensure accessibility compliance.
        ScalableImageView(
            imageName: iconName, // The system name of the icon.
            baseSize: 30, // The default base size of the icon.
            sizeMultiplier: 0.8, // Multiplier for scaling the icon size.
            maxSize: 35 // The maximum allowed size of the icon.
        )
        .foregroundStyle(color ?? Color.white)
        .padding(AppConstants.Padding.small)
        .background(.ultraThinMaterial )
        .clipShape(Circle())
    }
}

#Preview {
    // Preview to visualize the SubHeaderIconView in Xcode.
    SubHeaderIconView(iconName: "house")
}
