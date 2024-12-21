//
//  HeaderIconView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

import SwiftUI

struct HeaderIconView: View {
    let iconName: String
    var color: Color?
    var body: some View {
        ScalableImageView(imageName: iconName, baseSize: 35, sizeMultiplier: 0.8, maxSize: 40)
            .foregroundStyle(color ?? Color.white)
    }
}

#Preview {
    HeaderIconView(iconName: "testing")
}
