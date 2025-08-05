//
//  SubNavigationCloseButtonView.swift
//  EasyStride
//
//  Created by Zlanny on 12/26/24.
//

import SwiftUI
/// A close button for the navigation toolbar.
struct SubNavigationCloseButtonView: View {
    @Binding var presentationMode: PresentationMode
    var enableVibration: Bool = true
    var color: Color?
    var body: some View {
        Button {
            if enableVibration {
                triggerVibration(for: .impactOccurred)
            }
            $presentationMode.wrappedValue.dismiss()
        } label: {
            SubHeaderIconView(iconName: AppConstants.IconNames.plus, color: (color != nil) ? color : color)
                .rotationEffect(.degrees(45))
        }
        
    }
    
    struct ConditionalBackground: ViewModifier {
        func body(content: Content) -> some View {
            if #available(iOS 2026, *) {
                content
            } else {
                content
                    .background(.ultraThinMaterial).clipShape(Circle())
            }
        }
    }
}

//#Preview {
//    var presentationMode: PresentationMode
//    SubNavigationCloseButtonView(presentationMode: .constant(), rouitne: nil, reminder: nil)
//}

