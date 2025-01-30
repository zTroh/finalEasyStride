import SwiftUI

import SwiftUI

// MARK: - BackgroundColor
/// A reusable SwiftUI view that displays a randomly selected background color
/// with a gradient-like blur effect when the view first appears.
struct BackgroundColor: View {
    // MARK: - Properties

    /// An array of colors used for the background.
    private let colorPhases = [
        Color(AppConstants.Colors.checkStatusColor),
        Color.blue,
        Color.black,
        Color.red,
        Color.orange,
        Color.purple,
        Color.pink,
    ]

    /// Tracks the randomly selected color index.
    @State private var selectedColorIndex: Int?

    // MARK: - Body
    var body: some View {
        GeometryReader { _ in
           
                
            VStack {
                RoundedRectangle(cornerRadius: 0) // Full-width rectangle
                    .fill(.clear)
                    .frame(height: 300) // Fixed height for the animated background
                    .overlay {
                        if let phase = selectedColorIndex.flatMap({ colorPhases[safeIndex: $0] }) {
                            phase // Overlay the selected color
                                .blur(radius: 150.0) // Apply blur for gradient effect
                        }
                    }
            }
            .padding(.horizontal)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .background(Color(UIColor.systemGroupedBackground).ignoresSafeArea())
            .onAppear {
                selectRandomColor()
            }
        }
    }

    // MARK: - Helper Methods

    /// Selects a random color index when the view appears.
    private func selectRandomColor() {
        selectedColorIndex = Int.random(in: 0..<colorPhases.count)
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
/// Preview for the `BackgroundColor` view to visualize the behavior.
#Preview {
    BackgroundColor()
}
