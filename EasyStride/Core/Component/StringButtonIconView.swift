//
//  StringButtonIconView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

import SwiftUI

struct StringButtonIconView: View {
    let title: String
    var color: Color?
    
    var body: some View {
        ScalableImageView(imageName: title, baseSize: 16, sizeMultiplier: 1.0, maxSize: 35)
            .foregroundStyle(color ?? Color.white)
    }
}

#Preview {
    StringButtonIconView(title: "pluse")
}
