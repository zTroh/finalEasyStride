//
//  SettingSectionIconView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

import SwiftUI

struct MainIconView: View {
    let iconName: String
    var color: Color?
    var body: some View {
        if #available(iOS 26.0, *) {
            ScalableImageView(imageName: iconName, baseSize: 30, sizeMultiplier: 0.8, maxSize: 30)
                .foregroundStyle( getTextColor(for: color ?? .white))
        } else {
            ScalableImageView(imageName: iconName, baseSize: 30, sizeMultiplier: 0.8, maxSize: 30)
                .foregroundStyle(color ?? Color.white)
        }
    }
}


struct SettingSectionIconView: View {
    let iconName: String
    var color: Color?
    var body: some View {

        ScalableImageView(imageName: iconName, baseSize: 20, sizeMultiplier: 0.8, maxSize: 25)
                .foregroundStyle(color ?? Color.white)
        
    }
}



#Preview {
    MainIconView(iconName: "plus")
}

