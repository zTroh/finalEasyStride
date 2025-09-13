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
    let colorScheme: ColorScheme
    
    var body: some View {
        if #available(iOS 20.6, * ){
            Button(action: resetOffsets) {
                HStack(spacing: AppConstants.Spacing.small) {
                    if historyVModel.currentMonthOffset < 0 {
                        DefaultTextView(title: "Back", color: settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black)
                            .padding(.leading)
                        HeaderIconView(iconName: "arrow.uturn.right.circle.fill", color: settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black)
                    } else {
                        HeaderIconView(iconName: "arrow.uturn.backward.circle.fill", color: settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black)
                
                        DefaultTextView(title: "Back", color: settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black)
                            .padding(.trailing)
                    }
                }
                .padding(.horizontal, 4)
                .padding(.vertical, 4)
                .modifier(GlassEffectIfAvailableModifier(color: Color.clear))
            }
            .transition(.move(edge: .trailing).combined(with: .opacity))
            .animation(.easeInOut, value: historyVModel.currentMonthOffset)
        } else {
            Button(action: resetOffsets) {
                HStack(spacing: AppConstants.Spacing.small) {
                    if historyVModel.currentMonthOffset < 0 {
                        DefaultTextView(title: "Back", color: getTextColor(for: settingVModel.selectedAccentColor))
                            .padding(.leading)
                        HeaderIconView(
                            iconName: "arrow.uturn.right.circle.fill",
                            color: getTextColor(
                                for: settingVModel.selectedAccentColor
                            ),
                            backGround: false
                        )
                    } else {
                        HeaderIconView(iconName: "arrow.uturn.backward.circle.fill", color: getTextColor(for: settingVModel.selectedAccentColor),  backGround: false)
                        DefaultTextView(title: "Back", color: getTextColor(for: settingVModel.selectedAccentColor))
                            .padding(.trailing)
                    }
                }
                .background(settingVModel.selectedAccentColor)
                .clipShape(Capsule())
            }
            .transition(.move(edge: .trailing).combined(with: .opacity))
            .animation(.easeInOut, value: historyVModel.currentMonthOffset)
            .modifier(GlassEffectIfAvailableModifier(color: Color.clear))
        }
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
    let historyVM = HistoryViewModel(settingViewModel: SettingViewModel())

    BackToCurrentMonthButtonView(mainVModel: mainVM, settingVModel: settingVM, historyVModel: historyVM, colorScheme: .light)
}
