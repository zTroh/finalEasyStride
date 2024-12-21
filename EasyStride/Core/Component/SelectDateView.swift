//
//  SelectDateView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/21/24.
//

import SwiftUI

struct SelectDateView: View {
    @Environment(\.sizeCategory) var sizeCategory  // Observe the user's preferred font size
    @Binding var selectedDate:Date
    var body: some View {
        HStack {
            SettingSectionIconView(iconName: "calendar.badge.clock")
            MidStringView(title: "Date")
            Spacer()
            DatePicker("Date", selection: $selectedDate, displayedComponents: .date)
                .labelsHidden()
                .font(fontForSizeCategory(sizeCategory))
        }
    }
}

#Preview {
    SelectDateView(selectedDate: .constant(Date()))
}
