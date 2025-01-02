import SwiftUI

/// A struct representing the animation state of a letter in the launch screen animation.
struct LetterAnimationState: Equatable {
    var offset: CGSize
    var opacity: Double
}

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
    @State private var animationStates: [LetterAnimationState] = []

    // MARK: - Body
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
                        .offset(animationStates[safe: index]?.offset ?? .zero)
                        .opacity(animationStates[safe: index]?.opacity ?? 0)
                        .animation(.easeInOut(duration: 0.5).delay(Double(index) * 0.05), value: animationStates[safe: index])
                }
            }
            .offset(y: 110) // Offset the word vertically for better alignment
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white) // Set the background color
        .edgesIgnoringSafeArea(.all) // Extend the view to cover the screen
        .onAppear {
            startAnimation()
        }
    }

    // MARK: - Helper Methods

    /// Starts the animation for each letter in the word with a cascading effect.
    private func startAnimation() {
        // Initialize animation states
        animationStates = Array(repeating: LetterAnimationState(offset: CGSize(width: CGFloat.random(in: -200...200), height: CGFloat.random(in: -200...200)), opacity: 0), count: word.count)
        
        for index in 0..<word.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + (Double(index) * 0.05)) {
                animationStates[index] = LetterAnimationState(offset: .zero, opacity: 1)
            }
        }

        // Make the view disappear after all animations complete.
        let totalAnimationDuration = Double(word.count) * 0.05 + 1 // Faster total animation time
        DispatchQueue.main.asyncAfter(deadline: .now() + totalAnimationDuration) {
            viewVisible = false // Set the view visibility to false to transition away
        }
    }
}

// MARK: - Array Safe Index Extension
extension Array {
    /// Safely retrieves the element at the specified index.
    subscript(safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

#Preview {
    LaunchScreenAnimationView(viewVisible: .constant(true))
}
