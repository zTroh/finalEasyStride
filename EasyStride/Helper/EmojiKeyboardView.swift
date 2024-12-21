import SwiftUI
import UIKit

//// MARK: - EmojiKeyboardView (UIViewRepresentable)
///// A SwiftUI view that wraps a custom UITextField to show an emoji-only keyboard.
struct EmojiKeyboardView: UIViewRepresentable {
    
    // MARK: - Properties
    @Binding var text: String // The text bound to the SwiftUI view
    @Binding var isFirstResponder: Bool // Tracks whether the text field should be the first responder
    
    // MARK: - UIViewRepresentable Methods
    /// Creates the custom UITextField to be used in the SwiftUI view.
    /// - Parameter context: The context object containing the coordinator.
    /// - Returns: A configured instance of `CustomTextField`.
    func makeUIView(context: Context) -> CustomTextField {
        let textField = CustomTextField()
        textField.delegate = context.coordinator
        textField.keyboardType = .default
        textField.tintColor = .clear // Hide the cursor
        
        // Set the size of the UITextField
        textField.frame.size = CGSize(width: AppConstants.Sizes.textFieldWidth, height: AppConstants.Sizes.textFieldHeight)
        
        // Remove autocorrect and suggestions
        textField.autocorrectionType = .no
        textField.spellCheckingType = .no
        
        // Automatically show the keyboard if `isFirstResponder` is true
        if isFirstResponder {
            textField.becomeFirstResponder()
        }
        
        return textField
    }
    
    /// Updates the UIView when the SwiftUI state changes.
    /// - Parameters:
    ///   - uiView: The `CustomTextField` to update.
    ///   - context: The context object containing the coordinator.
    func updateUIView(_ uiView: CustomTextField, context: Context) {
        uiView.text = text
        
        // Manage the first responder status based on the binding value
        if isFirstResponder && !uiView.isFirstResponder {
            let didBecomeFirstResponder = uiView.becomeFirstResponder()
            if !didBecomeFirstResponder {
                print("Failed to become first responder")
            }
        } else if !isFirstResponder && uiView.isFirstResponder {
            // Allow keyboard dismissal only when the user clicks the button
            uiView.enableDismissal()
            let didResignFirstResponder = uiView.resignFirstResponder()
            if !didResignFirstResponder {
                print("Failed to resign first responder")
            }
        }
    }
    
    /// Creates the coordinator to manage interaction between the UITextField and SwiftUI.
    /// - Returns: A configured instance of `Coordinator`.
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    // MARK: - Coordinator
    /// A coordinator to manage the interaction between UITextField and SwiftUI.
    class Coordinator: NSObject, UITextFieldDelegate {
        
        // MARK: - Properties
        var parent: EmojiKeyboardView // Reference to the parent `EmojiKeyboardView`
        
        // MARK: - Initializer
        /// Initializes the coordinator with a reference to the parent view.
        /// - Parameter parent: The parent `EmojiKeyboardView`.
        init(_ parent: EmojiKeyboardView) {
            self.parent = parent
        }
        
        // MARK: - UITextFieldDelegate
        /// Determines whether the specified text should be changed.
        /// - Parameters:
        ///   - textField: The text field containing the text.
        ///   - range: The range of characters to be replaced.
        ///   - string: The replacement string.
        /// - Returns: A Boolean value indicating whether the text should be changed.
        func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
            // Allow only emoji input, up to a maximum of 5 characters
            let currentText = textField.text ?? ""
            let prospectiveText = (currentText as NSString).replacingCharacters(in: range, with: string)
            
            if prospectiveText.containsOnlyEmoji && prospectiveText.count <= AppConstants.Limit.emojiInput {
                parent.text = prospectiveText
                return false // Prevent further input after 5 emojis
            }
            return false
        }
    }
}


struct KeyboardResponsiveView<Content: View>: View {
    @State private var keyboardHeight: CGFloat = 0
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        ZStack {
            content
            Spacer()
                .frame(height: keyboardHeight) // Spacer to push the view above the keyboard
        }
        .onAppear {
            // Register keyboard notifications
            NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillShowNotification, object: nil, queue: .main) { notification in
                if let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
                    keyboardHeight = keyboardFrame.height
                }
            }

            NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillHideNotification, object: nil, queue: .main) { _ in
                keyboardHeight = 0
            }
        }
        .onDisappear {
            // Remove keyboard notifications when view disappears
            NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
            NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
        }
    }
}
