//
//  LaunchScreenAnimationView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/14/24.
import SwiftUI

/// A view that displays a launch screen animation with animated text and an image background.
struct LaunchScreenAnimationView: View {
    // MARK: - Properties
    
    /// Array of colors assigned to each letter in the animated word.
    let colors: [Color] = [.green, .green, .green, .green, .black, .black, .black, .black, .black, .black]
    
    /// Binding to determine the visibility of the view. Set to `false` when the animation completes.
    @Binding var viewVisible: Bool
    
    /// The word to animate, usually the app's name.
    let word = AppConstants.Titles.appName
    
    /// State array to track animation triggers for each letter in the word.
    @State private var animationTriggers: [Bool] = Array(repeating: false, count: 10)
    
    var body: some View {
        ZStack {
            // Background image
            Image(.easyStride)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Animated word
            HStack(spacing: 0) {
                ForEach(0..<word.count, id: \.self) { index in
                    let letter = String(word[word.index(word.startIndex, offsetBy: index)])
                    
                    // Each letter animates independently
                    Text(letter)
                        .font(.system(size: 60, weight: .bold))
                        .foregroundStyle(colors[index]) // Assign color based on the index
                        .offset(x: animationTriggers[index] ? 0 : CGFloat.random(in: -200...200),
                                y: animationTriggers[index] ? 0 : CGFloat.random(in: -200...200))
                        .opacity(animationTriggers[index] ? 1 : 0) // Fade-in effect
                        .animation(.easeInOut(duration: 0.5).delay(Double(index) * 0.05), value: animationTriggers[index]) // Faster duration and delay
                }
            }
            .offset(y: 110) // Offset the word vertically for better alignment
            .onAppear {
                startAnimation()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white) // Set the background color
        .edgesIgnoringSafeArea(.all) // Extend the view to cover the screen
    }
    
    // MARK: - Helper Methods
    
    /// Starts the animation for each letter in the word with a cascading effect.
    private func startAnimation() {
        for index in 0..<word.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + (Double(index) * 0.05)) { // Faster delay
                animationTriggers[index] = true
            }
        }
        
        // Make the view disappear after all animations complete.
        let totalAnimationDuration = Double(word.count) * 0.05 + 1 // Faster total animation time
        DispatchQueue.main.asyncAfter(deadline: .now() + totalAnimationDuration) {
            viewVisible = false // Set the view visibility to false to transition away
        }
    }
}

#Preview {
    LaunchScreenAnimationView(viewVisible: .constant(true))
}
