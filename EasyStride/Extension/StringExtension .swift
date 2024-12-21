//
//  StringExtension .swift
//  ActivityCalendar
//
//  Created by oldManny on 8/19/24.
//

import Foundation
// MARK: - String Extension
/// Extension to check if a string contains only emoji characters.
 extension String {
    var containsOnlyEmoji: Bool {
        return self.allSatisfy { $0.isEmoji }
    }
     var containsEmoji: Bool {
         unicodeScalars.contains { $0.properties.isEmojiPresentation || $0.properties.isEmoji }
     }
     // Helper function to ensure composed character sequences are properly handled as emojis
     func rangeOfComposedCharacterSequences(for string: String) -> NSRange? {
         let nsString = string as NSString
         var range: NSRange = NSRange(location: 0, length: 0)
         var composedRange: NSRange = NSRange(location: 0, length: 0)
         for index in 0..<nsString.length {
             composedRange = nsString.rangeOfComposedCharacterSequence(at: index)
             range = NSUnionRange(range, composedRange)
         }
         return range.length == nsString.length ? range : nil
     }
}
