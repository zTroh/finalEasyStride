//
//  SubTextView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/21/24.
//

//
//  SubTextView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on [Your Date].
//

import SwiftUI

// MARK: - SubTextView
/// A reusable view that displays text with a scalable size, adjustable color, and an optional larger size setting.
struct SubTextView: View {
    // MARK: - Properties
    let title: String // The text to display
    var bigZise: Bool = false // Determines whether the text should be displayed with a larger size
    var color: Color? // Optional color for the text; defaults to white if not provided

    // MARK: - Body
    var body: some View {
        ScalableTextView(
            bold: false, // The text is not bold
            text: title, // The content of the text
            baseFontSize: 10,
            maxFontSize: 18)
        .foregroundStyle(color ?? Color.white) // Applies the color or defaults to white
    }
}

// MARK: - Preview
#Preview {
    SubTextView(
        title: "Example Text", // Example text for the preview
        bigZise: true, // Demonstrates the larger size setting
        color: .blue // Sets the text color to blue
    )
}
