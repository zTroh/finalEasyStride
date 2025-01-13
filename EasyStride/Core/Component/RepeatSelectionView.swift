//
//  RepeatSelectionView.swift
//  EasyStride
//
//  Created by Zlanny on 1/11/25.
//

import SwiftUI

struct RepeatSelectionView: View {
    @Binding var selectedRepeatOption: String
    let repeatOptions: [String]
    var color: Color = .white
    var body: some View {
            HStack {
                SettingSectionIconView(iconName:"repeat", color: color)
                MidStringView(title: "Repeat", color: color)
                Picker("", selection: $selectedRepeatOption) {
                    ForEach(repeatOptions, id: \.self) { option in
                        Text(option).tag(option)
                    }
                }
                .pickerStyle(.menu) // Display as a dropdown menu
                .frame(maxWidth: .infinity, alignment: .trailing)
                
            }
    }
}

#Preview {
    RepeatSelectionView(selectedRepeatOption: .constant("Never"), repeatOptions: ["Never", "Daily", "Weekly", "Monthly", "Yearly"])
}
