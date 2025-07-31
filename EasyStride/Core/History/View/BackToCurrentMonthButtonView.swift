//
//  BackToCurrentMonthButtonView.swift
//  EasyStride
//
//  Created by Zlanny on 7/31/25.
//

import SwiftUI

struct BackToCurrentMonthButtonView: View {
    // MARK: - Bindings
    @Bindable var mainVModel: MainViewModel
    @Bindable var settingVModel: SettingViewModel
    @Bindable var historyVModel: HistoryViewModel
    
    
    var body: some View {
        Button(action: resetOffsets) {
            HStack(spacing: AppConstants.Spacing.small) {
                if historyVModel.currentMonthOffset < 0 {
                    MidStringView(title: "Back", color: getTextColor(for: settingVModel.selectedAccentColor))
                        .padding(.leading)
                    HeaderIconView(iconName: "arrow.uturn.right.circle.fill", color: getTextColor(for: settingVModel.selectedAccentColor))
                } else {
                    HeaderIconView(iconName: "arrow.uturn.backward.circle.fill", color: getTextColor(for: settingVModel.selectedAccentColor))
                    MidStringView(title: "Back", color: getTextColor(for: settingVModel.selectedAccentColor))
                        .padding(.trailing)
                }
            }
            .padding(.horizontal, 4)
            .padding(.vertical, 4)
            .background(settingVModel.selectedAccentColor)
            .clipShape(Capsule())
        }
        .transition(.move(edge: .trailing).combined(with: .opacity))
        .animation(.easeInOut, value: historyVModel.currentMonthOffset)
    }
    private func resetOffsets() {
        withAnimation {
            if settingVModel.inAppHaptics {
                triggerVibration(for: .impactOccurred)
            }
            historyVModel.resetOffsets()
        }
    }
}

#Preview {
    // Create mock view models
    let settingVM = SettingViewModel()
    let mainVM = MainViewModel()
    let historyVM = HistoryViewModel()
    
    BackToCurrentMonthButtonView(mainVModel: mainVM, settingVModel: settingVM, historyVModel: historyVM)
}
