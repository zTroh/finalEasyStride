//
//  HeaderIconView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

import SwiftUI

/// A reusable view component to display a header icon with scalability and customizable appearance.
struct HeaderIconView: View {
    // MARK: - Properties
    let iconName: String                 // Name of the system or custom icon to display
    var color: Color = .white            // Foreground color for the icon (default: white)
    var showsBackground: Bool = true     // Whether to show a circular material background on pre-iOS 26
    var accessibilityLabel: String? = nil // Optional accessibility label for VoiceOver

    // MARK: - Initializers
    init(iconName: String, color: Color = .white, showsBackground: Bool = true, accessibilityLabel: String? = nil) {
        self.iconName = iconName
        self.color = color
        self.showsBackground = showsBackground
        self.accessibilityLabel = accessibilityLabel
    }

    // Scales with Dynamic Type for better accessibility
    @ScaledMetric(relativeTo: .body) private var baseSizeScaled: CGFloat = 30

    // MARK: - Body
    var body: some View {
        if #available(iOS 26.0, *) { // iOS 26+
            content
                .foregroundStyle(color)
                .accessibilityLabel(accessibilityText)
        } else {
            content
                .foregroundStyle(color)
                .padding(5)
                .background {
                    showsBackground ? Circle().fill(.ultraThinMaterial) : nil
                }
                .accessibilityLabel(accessibilityText)
        }
    }

    // MARK: - Shared Content
    private var content: some View {
        ScalableImageView(
            imageName: iconName,
            baseSize: baseSizeScaled,
            sizeMultiplier: 1.0,
            maxSize: 35
        )
    }

    // MARK: - Accessibility
    private var accessibilityText: Text {
        if let label = accessibilityLabel, !label.isEmpty {
            return Text(label)
        }
        // Fallback generic label if none provided
        return Text("Icon")
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 16) {
        HeaderIconView(iconName: "gearshape", color: .white, showsBackground: true, accessibilityLabel: "Settings")
        HeaderIconView(iconName: "pencil", color: .blue, showsBackground: false, accessibilityLabel: "Edit")
    }
    .padding()
    .background(.black)
}

