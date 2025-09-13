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
struct SubHeaderTextView: View {
    /// The title to display in the subheader.
    let title: String
    /// The color of the text. Defaults to white if not provided.
    var color: Color?
	var bold: Bool = true
    var glassNamespace: Namespace.ID?
    
    var body: some View {
        if #available(iOS 20.6, *) {
            let scalableText = ScalableTextView(
                bold: bold, // Makes the text bold for emphasis.
                text: title,
				baseFontSize: 15, // Base font size for the text
                maxFontSize: 24 // The maximum allowed font size.
            )
				.foregroundStyle(
					color.map { AnyShapeStyle($0) } ?? AnyShapeStyle( // Use solid color if provided; otherwise, apply a gradient.
						LinearGradient(
							gradient: Gradient(colors: [Color.blue, Color.purple]), // Default gradient.
							startPoint: .leading,
							endPoint: .trailing
						)
					)
				)

            if let glassNamespace {
                scalableText.matchedTransitionSource(id: "createNewTask", in: glassNamespace)
            } else {
                scalableText
            }
        } else {
            // A scalable text view to ensure accessibility compliance.
            ScalableTextView(
                bold: bold, // Makes the text bold for emphasis.
                text: title,
				baseFontSize: 15,
                maxFontSize: 24 // The maximum allowed font size.
            )
			.foregroundStyle(
				color.map { AnyShapeStyle($0) } ?? AnyShapeStyle( // Use solid color if provided; otherwise, apply a gradient.
					LinearGradient(
						gradient: Gradient(colors: [Color.blue, Color.purple]), // Default gradient.
						startPoint: .leading,
						endPoint: .trailing
					)
				)
			)
        }
    }
}

#Preview {
    // Preview to visualize the SubHeaderTitleView in Xcode.
    SubHeaderTextView(title: "testing")
}
