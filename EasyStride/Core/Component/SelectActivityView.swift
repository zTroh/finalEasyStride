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
    var vModel: CreateReminderViewModel
    
    /// The binding to the title of the selected activity.
    @Binding var title: String
    
    /// The binding to the emoji representing the selected activity.
    @Binding var emoji: String
    
    /// Tracks whether the emoji picker is currently presented.
    @State private var isPresented = false

    // MARK: - Body
    var body: some View {
        HStack {
            // Button to trigger the emoji picker
            Button(emoji) {
                isPresented.toggle() // Toggles the emoji picker visibility
            }
            .emojiPicker(
                isPresented: $isPresented,                 // Controls emoji picker visibility
                selectedEmoji: $emoji,                    // Binding to the selected emoji
                arrowDirection: .up,                      // Arrow direction for the emoji picker
                horizontalInset: .zero,                   // Horizontal padding
                isDismissAfterChoosing: true,             // Auto-dismiss picker after selection
                selectedEmojiCategoryTintColor: .systemBlue, // Tint color for emoji categories
                feedBackGeneratorStyle: .light            // Haptic feedback style
            )
            .frame(width: 50, height: 50)                 // Button size
            .background(.white)                           // Button background
            .cornerRadius(20)                             // Rounded corners
            .font(.title)                                 // Font size for the emoji
            
            // Divider between emoji and text field
            MidStringView(title: "Or") // Displays "Or" between options
            
            // TextField for entering activity title
            TextField(text: $title) {
                MidStringView(title: "Enter activity")    // Placeholder text
            }
            .textFieldStyle(.roundedBorder)               // Rounded border for text field
            .onChange(of: title) { oldValue, newValue in
                vModel.enforceTextFieldLimits()           // Enforces text field input limits
            }
        }
    }
}

// MARK: - Preview
#Preview {
    SelectActivityView(
        vModel: CreateReminderViewModel(),    // Example view model
        title: .constant(""),                 // Example title binding
        emoji: .constant("")                  // Example emoji binding
    )
}
