//
//  MainTextView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/21/24.
//

import SwiftUI

struct MainTextView: View {
    let title: String
    var color: Color?
    
    var body: some View {
            ScalableTextView(bold: true, text: title, baseFontSize: 10, sizeMultiplier: 1.5, maxFontSize: 16)
            .foregroundStyle(color ?? Color.white)
    }
}

#Preview {
    MainTextView(title: "testing")
}
