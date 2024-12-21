//
//  MidStringView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

import SwiftUI

struct MidStringView: View {
    let title: String
    var color: Color?
    
    var body: some View {
            ScalableTextView(bold: true, text: title, baseFontSize: 15, sizeMultiplier: 1.5, maxFontSize: 25)
            .foregroundStyle(color ?? Color.white)
    }
}

#Preview {
    MidStringView(title: "testing")
}
