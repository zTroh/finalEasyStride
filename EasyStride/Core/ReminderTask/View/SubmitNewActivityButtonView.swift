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
        Button {
            if enablevibration {
                triggerVibration(for: .impactOccurred)
            }
            action()
        } label: {
            HStack() {
                MainIconView(iconName: AppConstants.IconNames.squareAndRrrow,color: getTextColor(for: color))
                MidStringView(title: isEditing ? "Update" : "Add", color: getTextColor(for: color))
            }
            .frame(maxWidth: .infinity)
        }
        .customButtonStyle(color: nil, backGroundColor: color)
        
    }
}

#Preview {
    SubmitNewActivityButtonView(color: .accent, isEditing: false) {
        
    }
}
