//
//  OnBoardingBackgroundView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

import SwiftUI

/// A dynamic and animated background view used for onboarding screens, adding a vibrant and interactive experience.
struct OnBoardingBackgroundView: View {
    // MARK: - Properties
    
    /// Tracks the animation state.
    @State private var animate = false
    
    /// Randomized size for the circles in the background.
    private var size: CGFloat {
        CGFloat.random(in: 50...200)
    }
    
    /// Randomized position offset for the circles.
    private var position: CGFloat {
        CGFloat.random(in: -250...250)
    }
    
    /// Array of colors to use for the circles.
    private let colors: [Color] = [.red, .green, .blue, .orange, .purple]
    
    var body: some View {
        ZStack {
            // Generate 10 randomly positioned and sized circles
            ForEach(0..<10) { _ in
                Circle()
                    .fill(colors.randomElement()!.opacity(0.1)) // Apply a random color with low opacity
                    .frame(width: size, height: size) // Set the size randomly
                    .offset(x: position, y: position) // Offset the position randomly
                    .scaleEffect(animate ? randomScale() : 1) // Scale the circle dynamically
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity) // Fill the entire screen
        .edgesIgnoringSafeArea(.all) // Extend beyond safe areas
        .drawingGroup() // Improve rendering performance
        .onAppear {
            // Trigger the animation on appear
            withAnimation(
                .interpolatingSpring(stiffness: 0.25, damping: 0.25)
                    .repeatForever() // Repeat animation indefinitely
                    .delay(randomDelay()) // Apply random delay for each animation cycle
                    .speed(randomSpeed()) // Apply random speed for the animation
            ) {
                animate = true
            }
        }
    }
    
    // MARK: - Helper Methods
    
    /// Generates a random delay for the animation.
    private func randomDelay() -> Double {
        Double.random(in: 0...2)
    }
    
    /// Generates a random speed for the animation.
    private func randomSpeed() -> Double {
        Double.random(in: 0.05...1.0)
    }
    
    /// Generates a random scale factor for the animation.
    private func randomScale() -> CGFloat {
        CGFloat.random(in: 0.1...2.0)
    }
}

#Preview {
    OnBoardingBackgroundView()
}
