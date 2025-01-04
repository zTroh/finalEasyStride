import SwiftUI

// MARK: - BackgroundColor
/// A reusable SwiftUI view that displays an animated gradient-like background
/// transitioning between a predefined set of colors with a blur effect.
struct BackgroundColor: View {
    // MARK: - Properties
    
    /// An array of colors used in the animation sequence.
    private let colorPhases = [
        Color(AppConstants.Colors.checkStatusColor),
        Color.blue,
        Color.black,
        Color.red,
        Color.orange,
        Color.purple,
        Color.pink,
        Color.white
    ]
    
    /// Tracks the current animation phase index.
    @State private var currentPhaseIndex: Int = 0

    // MARK: - Body
    var body: some View {
        GeometryReader { _ in
            VStack {
                RoundedRectangle(cornerRadius: 0) // Full-width rectangle
                    .fill(.clear)
                    .frame(height: 300) // Fixed height for the animated background
                    .overlay {
                        if let phase = colorPhases[safeIndex: currentPhaseIndex] {
                            phase // Overlay the current color
                                .blur(radius: 150.0) // Apply blur for gradient effect
                        }
                    }
                    .animation(.easeInOut(duration: 10), value: currentPhaseIndex)
                    .onAppear {
                        startPhaseAnimation()
                    }
            }
            .padding(.horizontal)
            .frame(maxWidth: .infinity,maxHeight: .infinity, alignment: .center)
            .background(Color(UIColor.systemGroupedBackground).ignoresSafeArea())
        }
    }
    
    // MARK: - Helper Methods
    
    /// Starts the animation loop for transitioning through color phases.
    private func startPhaseAnimation() {
        Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { _ in
            withAnimation {
                currentPhaseIndex = (currentPhaseIndex + 1) % colorPhases.count
            }
        }
    }
}

// MARK: - Safe Index Extension
extension Array {
    /// Safely retrieves the element at the specified index.
    ///
    /// - Parameter index: The index to access.
    /// - Returns: The element at the specified index, or `nil` if the index is out of bounds.
    subscript(safeIndex index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

// MARK: - Preview
/// Preview for the `BackgroundColor` view to visualize the animation.
#Preview {
    BackgroundColor()
}
