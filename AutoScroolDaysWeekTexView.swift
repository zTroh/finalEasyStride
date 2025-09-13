//
//  AutoScroolDaysWeekTexView.swift
//  EasyStride
//
//  Created by Zlanny on 9/13/25.
//

import SwiftUI

struct AutoScroolDaysWeekTexView: View {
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
				baseFontSize: 20, // Base font size for the text
				sizeMultiplier: 2.0,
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
    AutoScroolDaysWeekTexView(title: "testing")
}
