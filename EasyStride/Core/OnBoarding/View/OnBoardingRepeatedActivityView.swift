//
//  OnBoardingRepeatedActivityView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

import SwiftUI

struct OnBoardingRepeatedActivityView: View {
    @State private var startDate = Date()
    @State private var title: String = ""
    @State private var emoji: String = ""
    @State private var selectedDays = Set<DayOfWeek>() // Store selected days of the week
    @State private var alertOptions: [AlertTime] = AlertTime.allCases
    @State private var selectedAlert: AlertTime = .none
    var color: Color
    var weekStart: WeekStart
    var onCompletion: (() -> Void)? = nil
    var body: some View {
            ZStack(alignment: .bottom) {
                VStack {
//                    AlertOptionsView(selectedAlert: $selectedAlert)
                    SecondaryMessageView(message: "Choose your activity days, set reminders")
                        .padding(.top, 40)
//
                    ScrollView(.vertical) {
                        
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    GroupBox {
                        SelectDaysOfTheWeekView(selectedDays: $selectedDays, weekStart: weekStart, colorTheBox: color, enableVibration: true)
                        Divider()
//                        SelectActivityView(vModel: CreateReminderViewModel, title: $title, emoji: $emoji)
                        Divider()
                        SelectTimeView(startDate: $startDate)
                        Divider()
                        Button {
                            onCompletion?()
                        } label: {
                            HStack {
                                MainIconView(iconName: "square.and.arrow.down")
                                DefaultTextView(title: "Save")
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .customButtonStyle(color: nil, backGroundColor: .black)
                    }

                }
                .padding()
                .preferredColorScheme(.dark)
            } // Load data when the view appears
        
    }
}

#Preview {
    OnBoardingRepeatedActivityView(color: .red, weekStart: .monday)
}
