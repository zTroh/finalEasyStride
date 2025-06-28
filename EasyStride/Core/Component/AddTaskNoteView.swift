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
            TextEditor(text: $notes)
            .padding(AppConstants.Spacing.small)
                .frame(minHeight: 100)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.gray.opacity(0.3))
                )
                .onChange(of: notes) { _, newValue in
                    vModel.enforceTextFieldLimits(prefix: vModel.maxCharacterLimit, textField: .notesLimit)
                }
    }
}

#Preview {
    AddTaskNoteView(vModel: AddActivityModelView(), notes: .constant(""))
}
