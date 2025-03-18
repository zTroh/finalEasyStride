//
//  AddTaskNoteView.swift
//  EasyStride
//
//  Created by Zlanny on 1/4/25.
//

import SwiftUI

struct AddTaskNoteView: View {
    var vModel: AddActivityModelView
    @State private var isExpanded: Bool = false // Tracks whether the section is expanded
    var color: Color?
    @Binding var notes: String     // Holds the input for notes
        
        var body: some View {
            VStack(alignment: .leading, spacing: 8) {
                // Header Section
                Button(action: {
                    withAnimation(.easeInOut) {
                        triggerVibration(for: .impactOccurred)
                        isExpanded.toggle() // Toggle expansion
                    }
                }) {
                    HStack {
                        SettingSectionIconView(iconName: AppConstants.IconNames.pluscircle, color: getTextColor(for: color ?? .white))
                            .fontWeight(.bold)
                        MidStringView(title: isExpanded ? "Add Note" : "Any details?", color: getTextColor(for: color ?? .white))
                        Spacer()
                        SettingSectionIconView(iconName: isExpanded ? AppConstants.IconNames.chevronUpn: AppConstants.IconNames.chevronDown, color: getTextColor(for: color ?? .white))
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .padding()
                    .foregroundColor(.white)
                    .background(Color (color ?? .red))
                }
                // Expanded Content
                if isExpanded {
                    TextField(AppConstants.AppMessage.noteTextFieldPlaceholder, text: $notes)
                        .padding()
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .onChange(of: notes) { oldValue, newValue in
                            
                            vModel.enforceTextFieldLimits(prefix: vModel.maxCharacterLimit, textField: .notesLimit)           // Enforces text field input limits
                        }
                }
            }
            .background(Color.gray.opacity(0.4))
            .cornerRadius(AppConstants.Sizes.cornerRadius)
        }
}

#Preview {
    AddTaskNoteView(vModel: AddActivityModelView(),notes: .constant("Hello World!"))
}
