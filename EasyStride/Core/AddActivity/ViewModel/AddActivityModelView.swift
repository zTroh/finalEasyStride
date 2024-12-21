//
//  AddActivityModelView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/7/24.
//
/*
import SwiftUI
@Observable
class AddActivityModelView {
    // MARK: - Published Properties
     var text: String = "" // Stores the text input from the emoji keyboard.
     var activities: [ActivityEmoji] = [] // Holds the list of emoji activities.
    private(set) var currentDay: EasyStride? // The currently selected or displayed day.
    let maxEmojiLimit = 10 // Allow up to 3 emojis per input
    let maxCharacterLimit = 500 // Allow up to 10 characters per input

    /// Computed property to get and set the current day.
    var accessCurrentDay: EasyStride? {
        get { currentDay }
        set { currentDay = newValue }
    }
    
    // MARK: - Activity Management
    /// Deletes the specified activity from the list of activities.
    /// - Parameter activity: The `ActivitiesEmojis` object to be deleted.
    func deleteActivity(_ activity: ActivityEmoji) {
        guard let index = activities.firstIndex(of: activity) else { return }
        activities.remove(at: index) // Removes the activity from the list.
    }

    // MARK: - Helper Methods
    /// Creates an array of `ActivitiesEmojis` objects from the input text.
    /// The input is filtered to include only emoji characters, which are then converted into activities.
    func createActivitiesFromEmojis() {
        let uniqueEmojis = Set(text.filter { $0.isEmoji }) // Filters and deduplicates emojis.
        uniqueEmojis.forEach { emoji in
            let newActivity = ActivityEmoji(name: String(emoji))
            if !activities.contains(where: { $0.name == newActivity.name }) {
                activities.insert(newActivity, at: 0) // Adds unique emojis as new activities.
            }
        }
    }
    func addExistingActivity(for day: EasyStride){
        for activity in day.activities {
            if !activities.contains(where: { $0.name == activity.name }) {
                activities.append(activity) // Adds existing activities to the view model.
            }
        }
    }
    // Determines if a string is an emoji, handling composed character sequences
    func isEmoji(_ text: String) -> Bool {
        return text.unicodeScalars.contains(where: { $0.properties.isEmojiPresentation || $0.properties.isEmoji })
            && text.rangeOfComposedCharacterSequences(for: text) != nil
    }
    // Extracts emojis from text, handling complex emoji sequences
     func extractEmojis(from text: String) -> [String] {
        // Use Swift's grapheme cluster to properly extract emojis including those with skin tones
        var emojis: [String] = []
        text.enumerateSubstrings(in: text.startIndex..<text.endIndex, options: .byComposedCharacterSequences) { (substring, _, _, _) in
            if let substring = substring, substring.containsEmoji {
                emojis.append(substring)
            }
        }
        return emojis
    }
    // Extracts non-emoji characters from text
     func extractNonEmojis(from text: String) -> [String] {
        return text.split { $0.isEmoji }
            .map { String($0) }
            .filter { !$0.containsEmoji }
    }

    // Handles the Done action and adds the input to the list
    func handleSubmit() {
        if !text.isEmpty {
            let emojis = extractEmojis(from: text)
            let characters = extractNonEmojis(from: text)

            // If both emojis and text are entered, only save emojis
            if !emojis.isEmpty {
                for emoji in Array(Set(emojis)).prefix(maxEmojiLimit) {
                    let newActivity = ActivityEmoji(name: String(emoji))
                    if !activities.contains(where: { $0.name == newActivity.name }) {
                        activities.insert(newActivity, at: 0) // Adds unique emojis as new activities.
                    }
                }
            }
            // If only text is entered, save the text (limit to 10 characters)
            else if !characters.isEmpty {
                let newActivity = ActivityEmoji(name: characters.prefix(maxCharacterLimit).joined())
                if !activities.contains(where: { $0.name == newActivity.name }) {
                    activities.insert(newActivity, at: 0) // Adds unique emojis as new activities.
                }
//                addActivityVModel.activities.append(newActivity)
            }
        }
    }
    // Enforces the text field limits (3 emojis or 10 characters max)
    func enforceTextFieldLimits() {
        let emojis = extractEmojis(from: text)
        let characters = extractNonEmojis(from: text).joined() // Join the array of characters into a single string

        // Limit emojis to maxEmojiLimit and text to maxCharacterLimit
        let limitedEmojis = emojis.prefix(maxEmojiLimit).joined() // Only allow up to 3 emojis
        let limitedCharacters = characters.prefix(maxCharacterLimit) // Only allow up to 10 characters

        // Combine emojis and text together, ensuring the limits apply
        text = limitedEmojis + limitedCharacters
    }

}

*/


import SwiftUI
@Observable
class AddActivityModelView {
    // MARK: - Published Properties
    var text: String = "" // Stores the text input from the emoji keyboard.
    // Limits for characters (screens) and emojis
    var selectedEmoji:String = "⚽️"
    let maxCharacterLimit = 500 // Allow up to 10 characters per input
    
    // Determines if a string is an emoji, handling composed character sequences
    func isEmoji(_ text: String) -> Bool {
        return text.unicodeScalars.contains(where: { $0.properties.isEmojiPresentation || $0.properties.isEmoji })
        && text.rangeOfComposedCharacterSequences(for: text) != nil
    }
    // Handles the Done action and adds the input to the list
    func handleSubmit(stringOrEmoji: StringOrEmoji)  -> ActivityEmoji{
        if stringOrEmoji == .emoji {
            
            return ActivityEmoji(name: selectedEmoji)
        }
        return ActivityEmoji(name: text)
    }
    
    // Enforces the text field limits (3 emojis or 10 characters max)
    func enforceTextFieldLimits() {
        // Only allow up to 3 emojis
        let limitedCharacters = String(text.prefix(maxCharacterLimit))
        // Combine emojis and text together, ensuring the limits apply
        text =  limitedCharacters
    }
    
}
enum StringOrEmoji {
    case string
    case emoji
}
