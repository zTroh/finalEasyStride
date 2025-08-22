//
//  GlassEffectIfAvailableModifier.swift
//  EasyStride
//
//  Created by Zlanny on 8/4/25.
//

import SwiftUI

struct GlassEffectIfAvailableModifier: ViewModifier {
    let color: Color
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular.tint(color).interactive())
        } else {
            content
        }
    }
}

struct CalendarGlassEffectModify: ViewModifier {
    let color: Color
    let isGlass: Bool
    func body(content: Content) -> some View {
        if isGlass {
            if #available(iOS 26.0, *) {
                content
                    .padding(AppConstants.Spacing.small)
                    .glassEffect(
                        .regular
                            .tint(color),
                        in: RoundedRectangle(
                            cornerRadius: AppConstants.Sizes.cornerRadius
                        )
                    )
            }
        } else {
            content
                .padding(AppConstants.Spacing.small)
                .background(color)
                .cornerRadius(AppConstants.Sizes.cornerRadius)
        }
    }
}
