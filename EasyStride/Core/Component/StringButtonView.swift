//
//  StringButtonView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/7/24.
//

import SwiftUI

struct StringButtonView: View {
    let title: String
    var color: Color?
    
    var body: some View {
            ScalableTextView(bold: false, text: title, baseFontSize: 20, sizeMultiplier: 1.5, maxFontSize: 35)
            .foregroundStyle(color ?? Color.white)
    }
}

#Preview {
    StringButtonView(title: "testing")
}
