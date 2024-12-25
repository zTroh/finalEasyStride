//
//  SelectActivityView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

import SwiftUI

struct SelectActivityView: View {
    var vModel: CreateReminderViewModel
    @Binding var title: String
    @Binding var emoji: String
    @State private var isPresented = false
    var body: some View {
        HStack {
            Button(emoji) {
                isPresented.toggle()
            }.emojiPicker(
                isPresented: $isPresented,
                selectedEmoji: $emoji,
                arrowDirection: .up,
                horizontalInset: .zero,
                isDismissAfterChoosing: true,
                selectedEmojiCategoryTintColor: .systemBlue,
                feedBackGeneratorStyle: .light
            )
            .frame(width: 50, height: 50)
            .background(.white)
            .cornerRadius(20)
            .font(.title)
            MidStringView(title: "Or")
            TextField(text: $title) {
                MidStringView(title: "Enter  activiry")
            }
            .textFieldStyle(.roundedBorder)
            .onChange(of: title, { oldValue, newValue in
                vModel.enforceTextFieldLimits()
            })
        }
    }
}

#Preview {
    SelectActivityView(vModel: CreateReminderViewModel(), title: .constant(""), emoji: .constant(""))
}
