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
    let iconView: () -> Content
    let action: () -> Void
    
    var body: some View {
        Button {
            withAnimation {
                if settingVModel.inAppHaptics {
                    triggerVibration(for: .impactOccurred)
                }
                action()
            }
        } label: {
            iconView()
        }
    }
}

