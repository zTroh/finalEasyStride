//
//  SettingViewModel.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/21/24.
//

import SwiftUI
import UIKit

@Observable class SettingViewModel {
    // MARK: - Published Properties
    // These properties are published so that SwiftUI views can automatically update when these properties change.
    var selectedAccentColor: Color
    var inAppSound: Bool
    var inAppHaptics: Bool
    var selectedLayout: String
    var selectedBackgroundColor: String
    var colorScheme: ColorSchemeOption = .dark
    
    // MARK: - UserDefaults Keys
    // These keys are used to save and load values from UserDefaults.
    private let accentColorKey = "selectedAccentColor"
    private let inAppSoundKey = "inAppSound"
    private let inAppHapticsKey = "inAppHaptics"
    private let selectedLayoutKey = "selectedLayout"
    private let selectedBackgroundColorKey = "selectedBackgroundColor"

    // MARK: - Initializer
    init() {
        // Load the saved values from UserDefaults or use default values.
        self.selectedAccentColor = SettingViewModel.loadColor(forKey: accentColorKey) ?? AppConstants.Colors.defaultAccentColors.randomElement()!
        self.inAppSound = UserDefaults.standard.bool(forKey: inAppSoundKey)
        self.inAppHaptics = UserDefaults.standard.bool(forKey: inAppHapticsKey)
        self.selectedLayout = UserDefaults.standard.string(forKey: selectedLayoutKey) ?? "Minimal"
        self.selectedBackgroundColor = UserDefaults.standard.string(forKey: selectedBackgroundColorKey) ?? "Dark"
    }

    // MARK: - Save Colors
    /// Saves the provided color to UserDefaults.
    private func saveColor(_ color: Color, forKey key: String) {
        let uiColor = UIColor(color)
        if let data = try? NSKeyedArchiver.archivedData(withRootObject: uiColor, requiringSecureCoding: false) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    // MARK: - Load Colors
    /// Loads a color from UserDefaults.
    private static func loadColor(forKey key: String) -> Color? {
        if let data = UserDefaults.standard.data(forKey: key) {
            do {
                if let uiColor = try NSKeyedUnarchiver.unarchivedObject(ofClass: UIColor.self, from: data) {
                    return Color(uiColor)
                }
            } catch {
                print("Failed to unarchive UIColor: \(error.localizedDescription)")
            }
        }
        return nil
    }

    // MARK: - Reset All Settings to Default
    /// Resets all settings to their default values.
    func resetToDefaults() {
        // Reset color settings to their default values.
        self.selectedAccentColor = AppConstants.Colors.defaultAccentColors.randomElement()!
        // Reset other settings to their default values.
        self.inAppSound = true
        self.inAppHaptics = true
        self.selectedLayout = "Minimal"
        self.selectedBackgroundColor = "Dark"

        // Optionally, delete saved settings from UserDefaults.
        deleteAllUserDefaults()
    }

    // MARK: - Delete All UserDefaults
    /// Deletes all stored settings from UserDefaults.
    private func deleteAllUserDefaults() {
        deleteAccentColor()
        deleteInAppSound()
        deleteInAppHaptics()
        deleteSelectedLayout()
        deleteSelectedBackgroundColor()
    }

    // MARK: - Save Other Settings
    /// Saves the in-app sound setting to UserDefaults.
    func saveInAppSound() {
        UserDefaults.standard.set(inAppSound, forKey: inAppSoundKey)
    }

    /// Saves the in-app haptics setting to UserDefaults.
    func saveInAppHaptics() {
        UserDefaults.standard.set(inAppHaptics, forKey: inAppHapticsKey)
    }

    /// Saves the selected layout setting to UserDefaults.
    func saveSelectedLayout() {
        UserDefaults.standard.set(selectedLayout, forKey: selectedLayoutKey)
    }

    /// Saves the selected background color setting to UserDefaults.
    func saveSelectedBackgroundColor() {
        UserDefaults.standard.set(selectedBackgroundColor, forKey: selectedBackgroundColorKey)
    }

    // MARK: - Save Color Settings
    /// Saves the selected accent color to UserDefaults.
    func saveAccentColor() {
        saveColor(selectedAccentColor, forKey: accentColorKey)
    }

    // MARK: - Share the app
    func shareApp() {
        guard let url = URL(string: "https://yourappurl.com") else { return }
        let activityViewController = UIActivityViewController(activityItems: [url], applicationActivities: nil)

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController?.present(activityViewController, animated: true, completion: nil)
        }
    }
    // MARK: - Delete Color Settings
    /// Deletes the stored accent color from UserDefaults.
    func deleteAccentColor() {
        UserDefaults.standard.removeObject(forKey: accentColorKey)
    }

    // MARK: - Delete Other Settings
    /// Deletes the stored in-app sound setting from UserDefaults.
    func deleteInAppSound() {
        UserDefaults.standard.removeObject(forKey: inAppSoundKey)
    }

    /// Deletes the stored in-app haptics setting from UserDefaults.
    func deleteInAppHaptics() {
        UserDefaults.standard.removeObject(forKey: inAppHapticsKey)
    }

    /// Deletes the stored layout setting from UserDefaults.
    func deleteSelectedLayout() {
        UserDefaults.standard.removeObject(forKey: selectedLayoutKey)
    }

    /// Deletes the stored background color setting from UserDefaults.
    func deleteSelectedBackgroundColor() {
        UserDefaults.standard.removeObject(forKey: selectedBackgroundColorKey)
    }
    
    func backgroundColor(colorScheme: ColorScheme) -> Color {
        switch selectedBackgroundColor {
        case "System":
            return (colorScheme == .dark) ? Color.black : Color.white
        case "Light":
            return Color.white
        default:
            return Color.black
            
        }
    }
    
    func returnStatusColor(dayStatus: Status) -> Color {
        switch dayStatus {
        case .none:
            return Color.clear
        case .checked:
            return Color(AppConstants.Colors.checkStatusColor)
        case .xmark:
            return Color(AppConstants.Colors.xmarkStatusColor)
        case .neutral:
            return Color(AppConstants.Colors.neutralStatusColor)
        }
    }
    
}

// MARK: - ColorSchemeOption Enum
// Enum to represent the app's color scheme options
enum ColorSchemeOption: String, CaseIterable, Identifiable {
    case light = "Light"
    case dark = "Dark"
    case system = "System"
    
    var id: String { self.rawValue }  // Return the raw value (used for SwiftUI pickers)
}
