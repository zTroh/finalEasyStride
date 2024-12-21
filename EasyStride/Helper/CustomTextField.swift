//
//  CustomTextField.swift
//  ActivityCalendar
//
//  Created by oldManny on 8/19/24.
//

import UIKit

// MARK: - CustomTextField
/// A custom `UITextField` that allows only emoji input, limits the input to 5 emojis, and manages keyboard dismissal.
class CustomTextField: UITextField {
    
    // MARK: - Private Properties
    private var allowDismissal = false // Controls whether the keyboard can be dismissed
    
    // MARK: - Initializers
    /// Initializes the text field with a given frame.
    /// - Parameter frame: The frame rectangle for the text field, measured in points.
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    /// Initializes the text field from a decoder.
    /// - Parameter coder: An unarchiver object.
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    // MARK: - Setup Method
    /// Sets up the custom properties and behavior of the text field.
    private func setup() {
        // Set a larger font size for emoji display
        self.font = UIFont.systemFont(ofSize: 40)
        
        // Add a shadow effect to the text
        self.layer.shadowColor = UIColor.black.cgColor
        self.layer.shadowOffset = CGSize(width: 2, height: 2)
        self.layer.shadowOpacity = 0.7
        self.layer.shadowRadius = 1.0
        
        // Limit the input to 5 emoji characters
        self.addTarget(self, action: #selector(textDidChange), for: .editingChanged)
        
        // Set a default custom size for the text field
        setCustomSize(width: AppConstants.Sizes.textFieldWidth, height: AppConstants.Sizes.textFieldHeight)
    }
    
    // MARK: - Custom Size
    /// Sets a custom size for the text field.
    /// - Parameters:
    ///   - width: The width of the text field.
    ///   - height: The height of the text field.
    private func setCustomSize(width: CGFloat, height: CGFloat) {
        self.frame.size = CGSize(width: width, height: height)
    }
    
    // MARK: - Keyboard Dismissal
    /// Overrides the default behavior to allow keyboard dismissal based on `allowDismissal` property.
    /// - Returns: A Boolean value indicating whether the text field resigned its first responder status.
    override func resignFirstResponder() -> Bool {
        return allowDismissal ? super.resignFirstResponder() : false
    }
    
    /// Enables the ability to dismiss the keyboard.
    func enableDismissal() {
        self.allowDismissal = true
    }
    
    // MARK: - Text Change Handling
    /// Ensures only emoji characters are allowed and limits the input to 5 emojis.
    @objc private func textDidChange() {
        guard let text = self.text else { return }
        
        // Filter out non-emoji characters and limit the text to 5 emojis
        let filteredText = text.filter { $0.isEmoji }
        self.text = filteredText.count > AppConstants.Limit.emojiInput ? String(filteredText.prefix(AppConstants.Limit.emojiInput)) : filteredText
        
        // Adjust the text field's width to fit the emoji content
        adjustWidthToFitText()
    }
    
    // MARK: - Width Adjustment
    /// Adjusts the text field's width dynamically to fit the content.
    private func adjustWidthToFitText() {
        guard let text = self.text else { return }
        let textWidth = (text as NSString).size(withAttributes: [.font: self.font ?? UIFont.systemFont(ofSize: 40)]).width
        self.frame.size.width = max(textWidth + 20, 60) // Add padding and enforce a minimum width
    }
}
