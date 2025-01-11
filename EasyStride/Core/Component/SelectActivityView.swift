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
import MCEmojiPicker

/// A view for selecting an activity by either choosing an emoji or entering a title.
struct SelectActivityView: View {
    // MARK: - Properties

    /// The view model managing the creation of reminders.
    var vModel: AddActivityModelView
    
    /// The binding to the title of the selected activity.
    @Binding var title: String
    
    /// Tracks whether the emoji picker is currently presented.
    @State private var isPresented = false

    // MARK: - Body
    var body: some View {
        HStack {
            TextField(text: $title) {
                Text("Enter \(vModel.taskType == .reminder ? "reminder's" : vModel.taskType == .routine ? "routine's" : "activity's")")
            }
            .frame(maxWidth: .infinity, maxHeight: 50)
            .textFieldStyle(OutlinedTextFieldStyle())               // Rounded border for text field
            .onChange(of: title) { oldValue, newValue in
                vModel.enforceTextFieldLimits()           // Enforces text field input limits
            }
            if !vModel.activityString.isEmpty {
                SettingSectionIconView(iconName:"eraser.line.dashed", color: .white)
                    .onTapGesture { vModel.activityString = "" }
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
