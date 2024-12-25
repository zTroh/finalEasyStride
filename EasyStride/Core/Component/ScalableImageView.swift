//
//  ScalableImageView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

import SwiftUI

// MARK: - ScalableImageView
/// A view that displays a resizable image whose size adjusts based on the system's preferred text size and a scaling multiplier.
struct ScalableImageView: View {
    // MARK: - Properties
    let imageName: String // The name of the image (e.g., system image)
    let baseSize: CGFloat // The base size for the image
    let sizeMultiplier: CGFloat // The multiplier to scale the image size
    let maxSize: CGFloat // The maximum allowable size for the image

    @Environment(\.sizeCategory) var sizeCategory // The user's preferred text size setting

    /// Computed property to determine the scaled size of the image
    var scaledSize: CGFloat {
        // Calculate the scaled size based on the base size and size multiplier
        let scaled = baseSize * sizeMultiplier * UIFontMetrics.default.scaledValue(for: 1.0)
        return min(scaled, maxSize) // Ensure the size does not exceed the maximum size limit
    }

    // MARK: - Body
    var body: some View {
        Image(systemName: imageName) // Use the provided image name
            .resizable() // Allow the image to resize
            .scaledToFit() // Maintain the aspect ratio while resizing
            .frame(width: scaledSize, height: scaledSize) // Set the image frame using the scaled size
    }
}

// MARK: - Preview
#Preview {
    ScalableImageView(
        imageName: "star.fill", // Example system image name
        baseSize: 20, // Base size for the image
        sizeMultiplier: 1.5, // Multiplier for scaling
        maxSize: 50 // Maximum size limit
    )
}
