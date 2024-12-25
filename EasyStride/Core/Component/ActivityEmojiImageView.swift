//
//  ActivityTextImageView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/7/24.
//

import SwiftUI

// MARK: - ActivityEmojiImageView
/// A reusable view for displaying a scalable text-based emoji or icon with customizable size and color.
struct ActivityEmojiImageView: View {
    let title: String // The text or emoji to be displayed.
    let smallImage: Bool // A flag to determine if the image should be rendered in a smaller size.
    var color: Color? = AppConstants.Colors.defaultAccentColors[0] // Optional color for the text, with a default value.
    
    var body: some View {
        ScalableTextView(
            bold: true, // Text is bold.
            text: title, // The displayed title or emoji.
            baseFontSize: smallImage ? 35 : 70, // Base font size, smaller if `smallImage` is true.
            sizeMultiplier: 2.5, // Multiplier for scaling text.
            maxFontSize: smallImage ? 35 : 70 // Maximum font size, smaller if `smallImage` is true.
        )
        .foregroundStyle(color ?? AppConstants.Colors.defaultAccentColors[0]) // Apply the provided color or default accent color.
    }
}

// MARK: - Preview
/// Preview for the `ActivityEmojiImageView`.
#Preview {
    ActivityEmojiImageView(
        title: "", // Example title or emoji.
        smallImage: false // Example configuration with the larger size.
    )
}
