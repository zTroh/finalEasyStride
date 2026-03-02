//
//  CreateNewActiviteButtonView.swift
//  EasyStride
//
//  Created by Zlanny on 7/19/25.
//

import SwiftUI

struct CreateNewActiviteButtonView: View {
    @Binding var createNewActivity: Bool
    var enablevibration: Bool
    var color: Color
    var glassNamespace: Namespace.ID?
    var body: some View {
        Group {
            Button {
                withAnimation {
                    if enablevibration {
                        triggerVibration(for: .impactOccurred)
                    }
                    createNewActivity.toggle()
                }
            } label: {
				SubHeaderTextView(
					title: createNewActivity ?  "Cancel" : "Create",
					color: getTextColor(for: color)
				)
            }
            .applyButtonStyle(tint: color)
        }
    }
}


#Preview {
    CreateNewActiviteButtonView(createNewActivity: .constant(true), enablevibration: true, color: .white)
}
