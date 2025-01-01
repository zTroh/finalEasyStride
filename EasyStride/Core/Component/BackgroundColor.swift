//
//  BackgroundColor.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/28/24.
//

import SwiftUI

// MARK: - BackgroundColor
/// A reusable SwiftUI view that displays an animated gradient-like background
/// transitioning between a predefined set of colors with a blur effect.
struct BackgroundColor: View {
    // MARK: - Properties
    /// An array of colors used in the animation sequence.
    private let colorPhases = [
        Color.red,
        Color(AppConstants.Colors.checkStatusColor),
        Color.blue,
        Color.black,
        Color.orange,
        Color.purple,
        Color.pink
    ]
    
    // MARK: - Body
    var body: some View {
        VStack {
            RoundedRectangle(cornerRadius: 0) // A full-width rectangle.
                .frame(height: 300) // Fixed height for the background element.
                .phaseAnimator(
                    colorPhases, // Animates through the array of colors.
                    content: { content, phase in
                        content
                            .overlay(phase) // Overlay the current phase (color) onto the rectangle.
                            .blur(radius: 150.0) // Apply a heavy blur for a gradient-like effect.
                    },
                    animation: { _ in .easeInOut(duration: 6) } // Smooth transition animation for 3 seconds.
                )
        }
        .padding(.horizontal) // Add horizontal padding to center the content.
        .frame(maxWidth: .infinity, alignment: .center) // Ensure the view spans the entire width of the screen.
        .background(Color(UIColor.systemGroupedBackground).ignoresSafeArea()) // Set a default background behind the animation.
    }
}

// MARK: - Preview
/// Preview for the `BackgroundColor` view to visualize the animation.
#Preview {
    BackgroundColor()
}
