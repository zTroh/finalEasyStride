//
//  DeleteIconView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/10/24.
//

import SwiftUI

/// A reusable view component to display a delete (trash) icon with scalability and customizable appearance.
struct DeleteIconView: View {
    // MARK: - Body
    /// The main body of the view, displaying a scalable trash icon.
    var body: some View {
        ScalableImageView(
            imageName: "trash",          // System-provided "trash" icon
            baseSize: 35,                // Default size of the icon
            sizeMultiplier: 1.0,         // Multiplier for scaling the icon size
            maxSize: 40                  // Maximum size the icon can scale to
        )
        .foregroundStyle(.white)         // Foreground color of the icon
    }
}

// MARK: - Preview
#Preview {
    DeleteIconView() // Preview for testing and visualizing the DeleteIconView
}
