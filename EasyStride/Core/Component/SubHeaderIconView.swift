//
//  SubHeaderIconView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/7/24.
//

import SwiftUI

struct SubHeaderIconView: View {
    let iconName: String
    var color: Color?
    var body: some View {
            ScalableImageView(imageName: iconName, baseSize: 30, sizeMultiplier: 0.8, maxSize: 35)
            .foregroundStyle(color ?? Color.white)
    }
}

#Preview {
    SubHeaderIconView(iconName: "house")
}
