//
//  MidStringView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

import SwiftUI

/// A scalable text view designed for mid-sized text with customizable styling.
struct DefaultTextView: View {
    // MARK: - Properties
    
    /// The main text to display in the view.
    let title: String
    
    /// The color of the text. Defaults to white if no color is provided.
    var color: Color?
	var bold: Bool = false
	var lineLimit: Int?

    var body: some View {
        // Scalable text with a focus on mid-sized font scaling
        ScalableTextView(
            bold: bold, // Makes the text bold
            text: title,
            maxFontSize: 22 // Maximum allowable font size
			, lineLimit: lineLimit
        )
        .foregroundStyle(color ?? Color.white) // Text color; defaults to white if not provided
    }
}

#Preview {
    DefaultTextView(title: "Testing MidStringView", color: .purple)
}
