//
//  MainTextView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/21/24.
//

import SwiftUI

struct MainTextView: View {
    let title: String
    var bigZise: Bool = false
    var color: Color?
    
    var body: some View {
        ScalableTextView(bold: true, text: title, baseFontSize: bigZise ? 20 : 10, sizeMultiplier: 1.5, maxFontSize: bigZise ? 25 : 16)
            .foregroundStyle(color ?? Color.white)
    }
}

#Preview {
    MainTextView(title: "testing")
}
