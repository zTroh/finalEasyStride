//
//  OnboardingWrapperView.swift
//  EasyStride
//
//  Created by Assistant on 11/15/25.
//

import SwiftUI

/// A wrapper view that shows onboarding on first launch, then shows the main app
struct OnboardingWrapperView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var showOnboarding = false
    
    var body: some View {
        ZStack {
            // Main app content
            MainView()
            
            // Onboarding overlay
            if !hasCompletedOnboarding || showOnboarding {
                OnboardingFlowView(onComplete: {
                    hasCompletedOnboarding = true
                    showOnboarding = false
                })
                .transition(.opacity)
            }
        }
        .onAppear {
            // Check if user needs to see onboarding
            if !hasCompletedOnboarding {
                showOnboarding = true
            }
        }
    }
}

#Preview {
    OnboardingWrapperView()
        .environment(SettingViewModel())
        .environment(MainViewModel())
        .environment(HistoryViewModel(settingViewModel: SettingViewModel()))
}
