//
//  SubTextView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/21/24.
//

import SwiftUI

struct SubTextView: View {
    let title: String
    var bigZise: Bool = false
    var color: Color?
    
    var body: some View {
        ScalableTextView(bold: false, text: title, baseFontSize: bigZise ? 15 : 10, sizeMultiplier: 1.5, maxFontSize: bigZise ? 20 : 16)
            .foregroundStyle(color ?? Color.white)
    }
}

#Preview {
    SubTextView(title: "")
}
