//
//  CharacterExtension.swift
//  ActivityCalendar
//
//  Created by oldManny on 8/19/24.
//

import Foundation
// MARK: - Character Extension
/// Extension to check if a character is an emoji.
extension Character {
    var isEmoji: Bool {
        unicodeScalars.contains { $0.properties.isEmojiPresentation || $0.properties.isEmoji }
    }
}
