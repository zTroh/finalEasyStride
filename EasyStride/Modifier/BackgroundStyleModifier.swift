//
//  BackgroundStyleModifier.swift
//  ActivitiyCalendar
//
//  Created by oldManny on 7/20/24.
//

import SwiftUI
import Lottie
// MARK: - Reusable Modifier
/// A view modifier for applying consistent background, corner radius, and overlay styles.
struct ActivityBackgroundWithOverlayModifier: ViewModifier {
    let resolvedColor: Color
    let cornerRadius: CGFloat
    let strokeColor: Color
    let strokeWidth: CGFloat
    var opacity: Double 

    func body(content: Content) -> some View {
        content
            .padding(AppConstants.Spacing.small)
            .background(resolvedColor.opacity(opacity))
            .cornerRadius(cornerRadius)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(strokeColor, lineWidth: strokeWidth)
                                           .foregroundStyle(
                                               .linearGradient(colors: [.black.opacity(0), .black.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                               .shadow(.inner(color: .white.opacity(0.5), radius: 0, x: 1, y: 1))
                                               .shadow(.inner(color: .black, radius: 5, x: -10, y: -10))
                                           )
                    .allowsHitTesting(false)
            }
    }
}
