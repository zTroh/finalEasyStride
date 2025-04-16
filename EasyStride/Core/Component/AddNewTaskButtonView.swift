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

    // MARK: - Animation State
    @State private var isAnimating: Bool = false

    // MARK: - Body
    var body: some View {
        ScalableImageView(
            imageName: iconName,    // Icon name
            baseSize: 40,           // Base size
            sizeMultiplier: 1.0,    // Multiplier
            maxSize: 45             // Max size
        )
        .scaleEffect(isAnimating ? 1.1 : 1.0) // 🔄 Scale up/down
        .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: isAnimating)
        .foregroundStyle(color ?? Color.white) // Icon color
        .shadow(color: (color ?? .white).opacity(0.4), radius: 4, x: 2, y: 2) // Drop shadow
        .onAppear {
            isAnimating = true // Start animation
        }
    }
}

#Preview {
    AddNewTaskButtonView(iconName: "plus.circle.fill", color: .blue)
}
