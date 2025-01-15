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
    var color: Color?
    var body: some View {
        Button {
            triggerVibration(for: .impactOccurred)
            $presentationMode.wrappedValue.dismiss()
        } label: {
            SubHeaderIconView(iconName: AppConstants.IconNames.plus, color: (color != nil) ? color : .white)
                .rotationEffect(.degrees(45))
        }
    }
}

//#Preview {
//    var presentationMode: PresentationMode
//    SubNavigationCloseButtonView(presentationMode: .constant(), rouitne: nil, reminder: nil)
//}
