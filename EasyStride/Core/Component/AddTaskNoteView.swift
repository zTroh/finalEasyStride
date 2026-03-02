//
//  AddTaskNoteView.swift
//  EasyStride
//
//  Created by Zlanny on 1/4/25.
//

import SwiftUI

struct AddTaskNoteView: View {
    var vModel: AddActivityModelView
    var color: Color? = nil
    @Binding var notes: String

    var body: some View {
            // Multiline text input
        ZStack {
            TextEditor(text: $notes)
            .padding(6)
                .frame(minHeight: 100)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.gray.opacity(0.3))
                )
                .onChange(of: notes) { _, newValue in
                    vModel.enforceTextFieldLimits(prefix: vModel.maxCharacterLimit, textField: .notesLimit)
                    
                }
            if vModel.notes.isEmpty {
                DefaultTextView(title: "Add a note for this activity", color: Color(UIColor.systemGray3))
            }
        }
    }
}

#Preview {
    AddTaskNoteView(vModel: AddActivityModelView(), notes: .constant(""))
}
