//
//  SelectActivityView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//
//
//  SelectActivityView.swift
//  EasyStride
//
//  Created by [Your Name] on [Today's Date].
//

import SwiftUI
//import MCEmojiPicker

/// A view for selecting an activity by either choosing an emoji or entering a title.
struct SelectActivityView: View {
    // MARK: - Properties\
    @FocusState private var isTextFieldFocused: Bool // For managing focus
    /// The view model managing the creation of reminders.
    var vModel: AddActivityModelView
    var color: Color = .white
    /// The binding to the title of the selected activity.
    @Binding var title: String
    
    /// Tracks whether the emoji picker is currently presented.
    @State private var isPresented = false

    // MARK: - Body
    var body: some View {
        HStack {
            TextField(text: $title) {
                Text("\(vModel.taskType == .reminder ? "Set a reminder" : vModel.taskType == .routine ? "Establish a consistent routine" : "Log an activity") \(vModel.taskType == .today ? "you completed today" : "")")
            }
            .tint(color)
            .frame(maxWidth: .infinity, maxHeight: 50)
            .focused($isTextFieldFocused)
            .textFieldStyle(OutlinedTextFieldStyle())
            .onChange(of: title) { oldValue, newValue in
                vModel.enforceTextFieldLimits(prefix: vModel.maxCharacterLimit, textField: .activityStringLimit)           // Enforces text field input limits
            }
            if !vModel.activityString.isEmpty {
                SettingSectionIconView(iconName:AppConstants.IconNames.eraser, color: color)
                    .onTapGesture { vModel.activityString = "" }
            }
        }
        .onAppear {
            // Automatically focus the text field when the view appears
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isTextFieldFocused = true
            }
        }

        
    }
}

// MARK: - Preview
#Preview {
    SelectActivityView(
        vModel: AddActivityModelView(),    // Example view model
        title: .constant("")                 // Example title binding
    )
}
