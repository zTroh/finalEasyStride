//
//  OnboardingLauncherButton.swift
//  EasyStride
//
//  Created by Assistant on 11/15/25.
//

import SwiftUI

/// A button that can be added to settings to re-launch the onboarding flow
struct OnboardingLauncherButton: View {
    @State private var showOnboarding = false
    
    var body: some View {
        Button {
            showOnboarding = true
        } label: {
            HStack {
                Image(systemName: "questionmark.circle.fill")
                    .foregroundStyle(.blue)
                
                Text("View App Tutorial")
                    .foregroundStyle(.primary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
                    .font(.caption)
            }
        }
        .sheet(isPresented: $showOnboarding) {
            OnboardingFlowView(onComplete: {
                showOnboarding = false
            })
        }
    }
}

#Preview {
    List {
        OnboardingLauncherButton()
    }
}
