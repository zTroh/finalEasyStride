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
        if #available(iOS 26.0, *) {
            ScalableImageView(
                imageName: iconName,
                baseSize: 30,
                sizeMultiplier: 0.8,
                maxSize: 35
            )
            .foregroundStyle(color ?? Color.white)
        } else {
            ScalableImageView(
                imageName: iconName,
                baseSize: 30,
                sizeMultiplier: 0.8,
                maxSize: 35
            )
            .foregroundStyle(color ?? Color.white)
            .padding(AppConstants.Padding.small)
            .background(.ultraThinMaterial)
            .clipShape(Circle())
        }
    }
}

#Preview {
    // Preview to visualize the SubHeaderIconView in Xcode.
    SubHeaderIconView(iconName: "house")
}
