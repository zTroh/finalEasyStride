//
//  SelectDaysOfTheWeekView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

import SwiftUI

struct SelectDaysOfTheWeekView: View {
    @Binding var selectedDays:Set<DayOfWeek> //
    var body: some View {
        HStack {
            ForEach(DayOfWeek.allCases, id: \.self) { day in
                Button(action: {
                    if selectedDays.contains(day) {
                        selectedDays.remove(day)
                    } else {
                        selectedDays.insert(day)
                    }
                    
                }) {
                    SmallStringButtonView(title: day.day, color: selectedDays.contains(day) ? Color.green : Color.white)
                        .frame(maxWidth: .infinity)
                        .cornerRadius(5)
                }
                .buttonStyle(BorderlessButtonStyle())
            }
        }
    }
}

#Preview {
    // Provide a constant value for preview
    SelectDaysOfTheWeekView(selectedDays: .constant(Set<DayOfWeek>([.monday, .wednesday])))
}
