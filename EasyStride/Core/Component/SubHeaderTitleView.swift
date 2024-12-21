//
//  SubHeaderTitleView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

import SwiftUI

struct SubHeaderTitleView: View {
    let title: String
    var color: Color?
    var body: some View {
        ScalableTextView(bold: true, text: title, baseFontSize: 16, sizeMultiplier: 1.5, maxFontSize: 20)
            .foregroundStyle(color ?? Color.white)
    }
}

#Preview {
    SubHeaderTitleView(title: "testing")
}
