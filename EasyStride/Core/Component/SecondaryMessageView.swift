//
//  SecondaryMessageView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/7/24.
//

import SwiftUI

struct SecondaryMessageView: View {
    let message: String
    var color: Color?
    var body: some View {
        ScalableTextView(bold: true, text: message, baseFontSize: 25, sizeMultiplier: 0.8, maxFontSize: 35)
            .foregroundStyle(color ?? Color.white)
    }
}

#Preview {
    SecondaryMessageView(message: "Second message")
}
