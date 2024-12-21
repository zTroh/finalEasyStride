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
    var body: some View {
            ScalableImageView(imageName: iconName, baseSize: 28, sizeMultiplier: 0.8, maxSize: 30)
            .foregroundStyle(color ?? Color.white)
    }}

#Preview {
    CheckBoxIconView(iconName: "house")
}
