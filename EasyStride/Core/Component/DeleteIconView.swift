//
//  DeleteIconView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/10/24.
//

import SwiftUI

struct DeleteIconView: View {
    var body: some View {
        ScalableImageView(imageName: "trash", baseSize: 35, sizeMultiplier: 1.0, maxSize: 40)
            .foregroundStyle(.white)
    }
}

#Preview {
    DeleteIconView()
}
