//
//  CustomButtonModifier.swift
//  ActivityCalendar
//
//  Created by oldManny on 8/24/24.
//

import SwiftUI

struct CustomButtonModifier: ViewModifier {
    let color: Color?
    let backGroundColor: Color?
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .frame(maxWidth: .infinity, maxHeight: AppConstants.Sizes.buttonHeight)
                .padding()
                .modifier(GlassEffectIfAvailableModifier(color: color ?? Color.white))
                
        } else {
            // Fallback on earlier versions
            content
                .frame(maxWidth: .infinity, maxHeight: AppConstants.Sizes.buttonHeight)
                .padding()
                .background(backGroundColor ?? Color.black)
                .foregroundStyle(color ?? Color.white) // Sets the text color of the button.
                .cornerRadius(AppConstants.Sizes.cornerRadius) // Rounds the corners of the button.
        }
    }
}
