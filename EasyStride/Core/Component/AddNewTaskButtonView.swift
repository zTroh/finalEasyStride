//
//  AddNewTaskButtonView.swift
//  EasyStride
//
//  Created by Zlanny on 3/13/25.
//

import SwiftUI

struct AddNewTaskButtonView: View {
    // MARK: - Properties
    let iconName: String          // Name of the system or custom icon to display
    var color: Color?             // Optional foreground color for the icon
    // MARK: - Body
    var body: some View {
        if #available(iOS 20.6, *){
            ScalableImageView(
                imageName: iconName,    // Icon name
                baseSize: 25,           // Base size
                sizeMultiplier: 1.0,    // Multiplier
                maxSize: 30             // Max size
            )
            .foregroundStyle(getTextColor(for: color ?? .white))
            .padding()
            .modifier(GlassEffectIfAvailableModifier(color: color ?? .white))
            
        } else {
            ScalableImageView(
                imageName: iconName,    // Icon name
                baseSize: 25,           // Base size
                sizeMultiplier: 1.0,    // Multiplier
                maxSize: 30             // Max size
            )
            .foregroundStyle(color ?? Color.white)
            .padding(AppConstants.Padding.small)
            .background(.ultraThinMaterial )
            .clipShape(Circle())
        }
    }
}

#Preview {
    AddNewTaskButtonView(iconName: "plus.circle.fill", color: .blue)
}
