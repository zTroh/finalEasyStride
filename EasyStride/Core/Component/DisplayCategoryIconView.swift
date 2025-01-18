//
//  DisplayCategoryIconView.swift
//  EasyStride
//
//  Created by Zlanny on 1/18/25.
//

import SwiftUI

struct DisplayCategoryIconView: View {
    let iconName: String
    var color: Color?
    var body: some View {
            ScalableImageView(imageName: iconName, baseSize: 20, sizeMultiplier: 0.8, maxSize: 25)
            .foregroundStyle(color ?? Color.white)
    }
}

#Preview {
    DisplayCategoryIconView(iconName: "plus")
}
