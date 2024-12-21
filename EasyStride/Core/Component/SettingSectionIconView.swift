//
//  SettingSectionIconView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

import SwiftUI

struct SettingSectionIconView: View {
    let iconName: String
    var color: Color?
    var body: some View {
            ScalableImageView(imageName: iconName, baseSize: 30, sizeMultiplier: 0.8, maxSize: 30)
            .foregroundStyle(color ?? Color.white)
    }
}

#Preview {
    SettingSectionIconView(iconName: "plus")
}
