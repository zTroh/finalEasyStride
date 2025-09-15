//
//  SelectColorView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/23/24.
//


import SwiftUI

/// A view that allows users to select a color from a predefined palette.
struct SelectColorView: View {
    // MARK: - Properties

    /// A binding to the currently selected color.
    @Binding var color: Color
    var enableVibrationFeedback: Bool = true
	var option: Bool = true
    /// A predefined list of available colors.
    let colors = [Color.blue, Color.green, Color.red, Color.orange, Color.black]
	let colors2 = [Color.blue, Color.green, Color.black]

    // MARK: - Body
    var body: some View {
        HStack(spacing: AppConstants.Spacing.small)  {
			ForEach(option ? colors : colors2, id: \.self) { colorItem in
                // Button for each color
                Button {
                    if enableVibrationFeedback {
                        triggerVibration(for: .impactOccurred)
                    }
                    color = colorItem // Update the selected color
                } label: {
                    Circle() // Represents the color
                        .fill(colorItem) // Fill with the current color
                        .frame(width: 30, height: 30) // Size of the color circle
                        .overlay(
                            // Highlight the selected color
                            Circle()
                                .strokeBorder(Color.white, lineWidth: color == colorItem ? 2 : 0)
                                .padding(2)
                        )
                }
                .buttonStyle(BorderlessButtonStyle())
                .modifier(GlassEffectIfAvailableModifier(color: colorItem))
            }
        }
    }
}


// MARK: - Preview
#Preview {
    SelectColorView(color: .constant(Color.clear), enableVibrationFeedback: true) // Example with a default color binding
}
