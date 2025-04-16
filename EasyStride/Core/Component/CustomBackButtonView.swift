//
//  CustomBackButtonView.swift
//  EasyStride
//
//  Created by Zlanny on 3/13/25.
//

import SwiftUI

struct CustomBackButtonView: View {
    @Environment(\.dismiss) var dismiss
        var title: String = "Back"
        var color: Color = .blue

        var body: some View {
            Button(action: {
                dismiss()
            }) {
                HStack {
                    Image(systemName: AppConstants.IconNames.chevronLeft)
                    Text(title)
                }
                .foregroundColor(color) // 🔹 Customizable Color
            }
        }
}

#Preview {
    CustomBackButtonView()
}
