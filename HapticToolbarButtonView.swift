//
//  HapticToolbarButtonView.swift
//  EasyStride
//
//  Created by Zlanny on 7/31/25.
//

import SwiftUI

struct HapticToolbarButton<Content: View>: View {
    @Environment(SettingViewModel.self) private var settingVModel
    let color: Color
    let haptic: VibrationType = .impactOccurred

    // Use @ViewBuilder to avoid intermediate AnyView allocations
    @ViewBuilder let iconView: () -> Content

    // Keep on main actor; mark sendable for safety. Stored closures are escaping by nature here.
    @MainActor let action: @Sendable () -> Void

    var body: some View {
        Button {
            // Trigger haptics without wrapping in animation to avoid unnecessary animation work
            if settingVModel.inAppHaptics {
                triggerVibration(for: haptic)
            }
            // Animate only the user-provided action if they expect animation
			action()
        } label: {
            iconView()
        }
    }
}
