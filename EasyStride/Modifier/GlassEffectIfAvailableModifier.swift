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

