//
//  StringButtonIconView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//
//
//  StringButtonIconView.swift
//  EasyStride
//
//  Created by [Your Name] on [Today's Date].
//

import SwiftUI

/// A reusable view component to display an icon in a scalable and customizable way.
struct StringButtonIconView: View {
    // MARK: - Properties
    
    /// The name of the system image or icon to display.
    let title: String
    
    /// The optional color for the icon. Defaults to white if not provided.
    var color: Color?
    
    // MARK: - Body
    var body: some View {
        ScalableImageView(
            imageName: title,         // Icon name passed to the ScalableImageView.
            baseSize: 16,            // The base size for the icon.
            sizeMultiplier: 1.0,     // Multiplier to adjust the size based on the environment.
            maxSize: 35              // The maximum size the icon can scale to.
        )
        .foregroundStyle(color ?? Color.white) // Apply the specified or default color.
    }
}

// MARK: - Preview
#Preview {
    StringButtonIconView(title: "plus") // Example usage of the view in the preview.
}
