//
//  HeaderMessageView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

import SwiftUI

struct HeaderMessageView: View {
    let message: String
    var color: Color?
    var body: some View {
        ScalableTextView(bold: true, text: message, baseFontSize: AppConstants.FontSize.baseFont, sizeMultiplier: 2.0, maxFontSize: AppConstants.FontSize.maxFont)
            .multilineTextAlignment(.center)
            .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.blue, Color.purple]), // Default gradient.
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
    }
}

#Preview {
    HeaderMessageView(message: "testing")
}
