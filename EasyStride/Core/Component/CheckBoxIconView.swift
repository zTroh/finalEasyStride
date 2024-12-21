//
//  CheckBoxIconView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/22/24.
//

import SwiftUI

struct CheckBoxIconView: View {
    let iconName: String
    var color: Color?
    var size: Bool = false
    var body: some View {
        ScalableImageView(imageName: iconName, baseSize: size ? 40 : 28, sizeMultiplier: size ? 1.0 : 0.8, maxSize: size ? 40 : 30)
            .symbolRenderingMode(.palette)
            .foregroundStyle(color ?? Color.white)
    }}

#Preview {
    CheckBoxIconView(iconName: "house", size: true)
}
