//
//  SelectTimeView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

import SwiftUI

struct SelectTimeView: View {
    @Binding var startDate:Date
    var body: some View {
        HStack {
            SettingSectionIconView(iconName: "clock.badge")
            DatePicker(selection: $startDate, displayedComponents: [.hourAndMinute]) {
                MidStringView(title: "Time (optinal)")
            }
        }
    }
}

#Preview {
    SelectTimeView(startDate: .constant(Date()))
}
