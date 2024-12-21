//
//  HeaderTitleView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/21/24.
//

import SwiftUI

struct HeaderTitleView: View {
    let title: String
    var color: Color?
    var bold: Bool?
    var body: some View {
        ScalableTextView(bold: bold ?? false, text: title, baseFontSize: 20, sizeMultiplier: 2.0, maxFontSize: 25)
            .foregroundStyle(color ?? Color.white)
    }
}

#Preview {
    HeaderTitleView(title: "testing")
}
