//
//  SubHeaderTitleView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

//
//  SubHeaderTitleView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

import SwiftUI

/// A view designed to display a subheader title with scalable text.
/// The font size and style adapt to the user's accessibility settings.
struct SubHeaderTitleView: View {
    /// The title to display in the subheader.
    let title: String
    /// The color of the text. Defaults to white if not provided.
    var color: Color?
    var glassNamespace: Namespace.ID?
    
    var body: some View {
        if #available(iOS 20.6, *) {
            let scalableText = ScalableTextView(
                bold: true, // Makes the text bold for emphasis.
                text: title, // The displayed text.
                baseFontSize: 16, // The default font size.
                sizeMultiplier: 1.5, // Multiplier for scaling.
                maxFontSize: 20 // The maximum allowed font size.
            )
                .foregroundStyle(color ?? Color.white) // Sets the text color, defaulting to white.
                
            if let glassNamespace {
                scalableText.matchedTransitionSource(id: "createNewTask", in: glassNamespace)
            } else {
                scalableText
            }
        } else {
            // A scalable text view to ensure accessibility compliance.
            ScalableTextView(
                bold: true, // Makes the text bold for emphasis.
                text: title, // The displayed text.
                baseFontSize: 16, // The default font size.
                sizeMultiplier: 1.5, // Multiplier for scaling.
                maxFontSize: 20 // The maximum allowed font size.
            )
            .foregroundStyle(color ?? Color.white) // Sets the text color, defaulting to white.
        }
    }
}

#Preview {
    // Preview to visualize the SubHeaderTitleView in Xcode.
    SubHeaderTitleView(title: "testing")
}
