//
//  TaskButtonView.swift
//  EasyStride
//
//  Created by Zlanny on 1/2/25.
//

import SwiftUI

// MARK: - TaskButton Component
/// A reusable component representing an individual task button with an icon and title.

struct TaskButtonView: View {
    @Environment(SettingViewModel.self) private var settingsViewModel
    @Environment(\.colorScheme) private var colorScheme
    var icon: String // System name for the button's icon.
    var iconColor: Color // Color of the icon.
    var backgroundColor: Color = .white
    var title: String // Title displayed below the icon.

    var body: some View {
        VStack(spacing: AppConstants.Spacing.small) {
            // Icon View
            CategoryIconView(iconName: icon, color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .black : .white : settingsViewModel.backgroundColor() == .dark ? .black : .white)
            // Title View
            CategoryTitleView(title: title, color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .black : .white : settingsViewModel.backgroundColor() == .dark ? .black : .white)
        }
        .frame(maxWidth: .infinity, minHeight: 150) // Flexible width and fixed minimum height.
        .background(backgroundColor) // White background for contrast.
        .cornerRadius(AppConstants.Sizes.cornerRadius) // Rounded corners for aesthetics.
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2) // Subtle shadow for a raised look.
    }
}

#Preview {
    TaskButtonView(icon: AppConstants.IconNames.calendar, iconColor: .checkStatus, title: "Routine")
        .environment(SettingViewModel())
}
