//
//  RepeatSelectionView.swift
//  EasyStride
//
//  Created by Zlanny on 1/11/25.
//

import SwiftUI

struct RepeatSelectionView: View {
    @Binding var selectedRepeatOption: RecurrenceType
    @State private var  recurrenceType: RecurrenceType = RecurrenceType.none
    var color: Color = .white
    var body: some View {
        HStack {
            MidStringView(title: "Repeat", color: color)
            Picker("", selection: $selectedRepeatOption) {
                ForEach(RecurrenceType.allCases, id: \.self) { option in
                    Text(option.rawValue).tag(option)
                }
            }
            .pickerStyle(.menu) // Display as a dropdown menu
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }
}

//#Preview {
//    RepeatSelectionView(selectedRepeatOption: .constant(.none), repeatOptions: RecurrenceType)
//}
