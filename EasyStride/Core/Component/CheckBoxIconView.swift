//
//  CheckBoxIconView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/22/24.
//

import SwiftUI

// MARK: - CheckBoxIconView
/// A customizable view for displaying scalable icons,
/// with optional color and size adjustments.
struct CheckBoxIconView: View {
    // MARK: - Properties
    /// The name of the SF Symbol or image to display.
    let iconName: CompletionStatus
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    /// A flag to toggle between two size configurations (large or small).
    var size: Bool = false
    // MARK: - Body
    var body: some View {
        ScalableImageView(
            imageName: iconName == .complete ? AppConstants.IconNames.CheckBoxCheckmark :  iconName == .xmardown ? AppConstants.IconNames.CheckBoxXmardown : AppConstants.IconNames.CheckBoxPending, // The name of the image or SF Symbol.
            baseSize: size ? 40 : 35, // Base size of the icon (40 for large, 28 for small).
            sizeMultiplier: size ? 1.0 : 0.8, // Adjust size scaling for the icon.
            maxSize: size ? 40 : 45 // Set the maximum size for the icon.
        )
        .foregroundStyle(iconName == .complete ? .white : iconName == .xmardown ? .white : settingVModel.selectedAccentColor ,
                         iconName == .complete ? Color(AppConstants.Colors.checkStatusColor) : iconName == .xmardown ? Color(AppConstants.Colors.xmarkStatusColor) : settingVModel.selectedAccentColor)
        .overlay(Circle().stroke(getTextColor(for: settingVModel.selectedAccentColor), lineWidth: 0.5))
    }
}

// MARK: - Preview
/// Preview for the `CheckBoxIconView` to test various configurations.
#Preview {
    VStack(spacing: 20) {
        // Preview with a large icon and a custom color.
        CheckBoxIconView(iconName: CompletionStatus(rawValue: "house") ?? .complete,size: true)
        
        // Preview with a small icon and the default color.
        CheckBoxIconView(iconName: CompletionStatus(rawValue: "checkmark.circle") ?? .pending, size: false)
    }
    .padding()
    .background(Color(UIColor.systemGroupedBackground).ignoresSafeArea()) // Background for contrast.
}
