//
//  ActivityTextImageView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/7/24.
//

import SwiftUI

struct ActivityEmojiImageView: View {
    let title: String
    let smallImage: Bool
    var color: Color? = AppConstants.Colors.defaultAccentColors[0]
    var body: some View {
        ScalableTextView(bold: true, text: title, baseFontSize: smallImage ? 35 : 70, sizeMultiplier: 2.5, maxFontSize: smallImage ? 35 : 70)
            .foregroundStyle(color ?? AppConstants.Colors.defaultAccentColors[0])
    }
}

#Preview {
    ActivityEmojiImageView(title: "", smallImage: false)
}
