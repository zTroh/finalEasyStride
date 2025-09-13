//
//  SwiftUIView.swift
//  EasyStride
//
//  Created by Zlanny on 7/19/25.
//

import SwiftUI

struct SubmitNewActivityButtonView: View {
    let color: Color
    let isEditing: Bool
    var enablevibration: Bool = true
    let action: () -> Void
    var body: some View {
        if #available(iOS 26.0, *) {
            Button {
                if enablevibration {
                    triggerVibration(for: .impactOccurred)
                }
                action()
            } label: {
                HStack() {
                    DefaultTextView(title: isEditing ? "Update" : "Add", color: getTextColor(for: color))
                }
                .padding()
                .frame(maxWidth: .infinity)

            }
            .modifier(GlassEffectIfAvailableModifier(color: color))
        } else {
            Button {
                if enablevibration {
                    triggerVibration(for: .impactOccurred)
                }
                action()
            } label: {
                HStack() {
                    DefaultTextView(title: isEditing ? "Update" : "Add", color: getTextColor(for: color))
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(color)
                .clipShape(Capsule())
            }
        }
        
    }
}

#Preview {
    SubmitNewActivityButtonView(color: .accent, isEditing: false) {
        
    }
}
