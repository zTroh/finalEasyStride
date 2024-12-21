//
//  BackgroundStyleModifier.swift
//  ActivitiyCalendar
//
//  Created by oldManny on 7/20/24.
//

import SwiftUI

struct ClearActivityBackGround: ViewModifier {
    // MARK: - Properties
    var clear: Bool // The background color to apply    // MARK: - Body
    var color: Color
    /// Applies the modifier to the given content.
    /// - Parameter content: The view to modify.
    /// - Returns: A view expanded to full screen with the specified background color.
    func body(content: Content) -> some View {
        if clear {
            content
                .background(.ultraThinMaterial)
            
        } else {
            content
                .background(color)
            
        }
    }
}

struct ShadowModifier: ViewModifier {
    var radius: CGFloat
    var xy: CGFloat
    func body(content: Content) -> some View {
        content
            .shadow(color: .gray, radius: radius, x: -xy, y: -xy)
            .shadow(color: .black, radius: radius, x: xy, y: xy)
    }
}
