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
    var isAutoScrollEnabled: Bool
    var selectedBackgroundColor: ColorSchemeOption
    var removeComplatedActivities: Bool
    var activityStrikethrough = true
    var weekStart: WeekStart
    var colorOfTheWeekEnd: Bool
    var changeBackgroundColorOnSwipe: Bool
	var backgroundColorf: Color
	var taskTransparency: Bool
    // MARK: - Initializer
    init() {
        // Load the saved values from UserDefaults or use default values.
        self.selectedAccentColor = SettingViewModel.loadColor(forKey: AppConstants.UserDefault.AppStorage.accentColorKey) ?? AppConstants.Colors.defaultAccentColors.randomElement()!
        self.inAppSound = UserDefaults.standard.object(forKey: AppConstants.UserDefault.AppStorage.inAppSoundKey) == nil ? true : UserDefaults.standard.bool(forKey: AppConstants.UserDefault.AppStorage.inAppSoundKey)
        self.inAppHaptics = UserDefaults.standard.object(forKey: AppConstants.UserDefault.AppStorage.inAppHapticsKey) == nil ? true : UserDefaults.standard.bool(forKey: AppConstants.UserDefault.AppStorage.inAppHapticsKey)
        self.isAutoScrollEnabled = UserDefaults.standard.object(forKey: AppConstants.UserDefault.AppStorage.isAutoScrollEnabled) == nil ? true : UserDefaults.standard.bool(forKey: AppConstants.UserDefault.AppStorage.isAutoScrollEnabled)
        self.selectedBackgroundColor = ColorSchemeOption(rawValue:
            UserDefaults.standard.string(forKey: AppConstants.UserDefault.AppStorage.selectedBackgroundColorKey) ?? ""
        ) ?? .dark
        self.removeComplatedActivities = UserDefaults.standard.object(forKey: AppConstants.UserDefault.AppStorage.removeComplatedActivitiesKey) == nil ? false : UserDefaults.standard.bool(forKey: AppConstants.UserDefault.AppStorage.removeComplatedActivitiesKey)
        self.activityStrikethrough = UserDefaults.standard.object(forKey: AppConstants.UserDefault.AppStorage.strikeThroughOnCompleteKey) == nil ? true : UserDefaults.standard.bool(forKey: AppConstants.UserDefault.AppStorage.strikeThroughOnCompleteKey)
        self.weekStart = WeekStart(rawValue: UserDefaults.standard.string(forKey: AppConstants.UserDefault.AppStorage.weekStartKey) ?? "Sunday") ?? .sunday
        self.colorOfTheWeekEnd = UserDefaults.standard.object(forKey: AppConstants.UserDefault.AppStorage.colorOfTheWeekEndKey) == nil ? true : UserDefaults.standard.bool(forKey: AppConstants.UserDefault.AppStorage.colorOfTheWeekEndKey)

        self.changeBackgroundColorOnSwipe = UserDefaults.standard.object(forKey: AppConstants.UserDefault.AppStorage.changeBackgroundColorOnSwipeKey) == nil ? false : UserDefaults.standard.bool(forKey: AppConstants.UserDefault.AppStorage.changeBackgroundColorOnSwipeKey)
		self.backgroundColorf = SettingViewModel.loadColor(forKey: AppConstants.UserDefault.AppStorage.backgroundColorfKey) ?? .black
		self.taskTransparency = UserDefaults.standard.object(forKey: AppConstants.UserDefault.AppStorage.taskTransparencyKey) == nil ? true : UserDefaults.standard.bool(forKey: AppConstants.UserDefault.AppStorage.taskTransparencyKey)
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
    func resetToDefaults() async {
        // Reset color settings to their default values.
        self.selectedAccentColor = AppConstants.Colors.defaultAccentColors.randomElement()!
        // Reset other settings to their default values.
        self.inAppSound = true
        self.inAppHaptics = true
        self.isAutoScrollEnabled = true
        self.selectedBackgroundColor = .system
        self.removeComplatedActivities = false
        self.weekStart = .sunday
        self.colorOfTheWeekEnd = false
        self.changeBackgroundColorOnSwipe = false
		self.backgroundColorf = .black
		self.taskTransparency = false

        // Optionally, delete saved settings from UserDefaults.
        await deleteAllUserDefaults()
    }

    // MARK: - Delete All UserDefaults
    /// Deletes all stored settings from UserDefaults.
    private func deleteAllUserDefaults() async {
        deleteAccentColor()
        deleteInAppSound()
        deleteInAppHaptics()
        deleteSelectedLayout()
        deleteSelectedBackgroundColor()
        deleteWeeklyAutoScroll()
        deleteRemoveCompletedActivities()
        deleteWeekStart()
        deleteStrikeThroughOnComplete()
        deleteColorOfTheWeekEnd()
        deleteChangeBackgroundColorOnSwipe()
		deleteBackgroundColorf()
		deleteTaskTransparency()
    }

    // MARK: - Save Other Settings
    /// Saves the in-app sound setting to UserDefaults.
    func saveInAppSound() {
        UserDefaults.standard.set(inAppSound, forKey: AppConstants.UserDefault.AppStorage.inAppSoundKey)
    }

    /// Saves the in-app haptics setting to UserDefaults.
    func saveInAppHaptics() {
        UserDefaults.standard.set(inAppHaptics, forKey: AppConstants.UserDefault.AppStorage.inAppHapticsKey)
    }
    /// Saves the in-app haptics setting to UserDefaults.
    func saveWeeklyAutoScroll() {
        UserDefaults.standard
            .set(
                isAutoScrollEnabled,
                forKey: AppConstants.UserDefault.AppStorage.isAutoScrollEnabled
            )
    }

    /// Saves the selected background color setting to UserDefaults.
    func saveSelectedBackgroundColor() {
        UserDefaults.standard.set(selectedBackgroundColor.rawValue, forKey: AppConstants.UserDefault.AppStorage.selectedBackgroundColorKey)
    }

    /// Saves the week start setting to UserDefaults.
    func saveWeekStart() {
        UserDefaults.standard.set(weekStart.rawValue, forKey: AppConstants.UserDefault.AppStorage.weekStartKey)
    }

    /// Saves the remove completed activities setting to UserDefaults.
    func saveRemoveCompletedActivities() {
        UserDefaults.standard.set(removeComplatedActivities, forKey: AppConstants.UserDefault.AppStorage.removeComplatedActivitiesKey)
    }

    /// Saves the strikeThroughOnComplete setting to UserDefaults.
    func saveStrikeThroughOnComplete() {
        UserDefaults.standard.set(activityStrikethrough, forKey: AppConstants.UserDefault.AppStorage.strikeThroughOnCompleteKey)
    }
    /// Saves the colorOfTheWeekEnd setting to UserDefaults.
    func saveColorOfTheWeekEnd() {
        UserDefaults.standard.set(colorOfTheWeekEnd, forKey: AppConstants.UserDefault.AppStorage.colorOfTheWeekEndKey)
    }


    /// Saves the changeBackgroundColorOnSwipe setting to UserDefaults.
    func saveChangeBackgroundColorOnSwipe() {
        UserDefaults.standard.set(changeBackgroundColorOnSwipe, forKey: AppConstants.UserDefault.AppStorage.changeBackgroundColorOnSwipeKey)
    }
    /// Saves the backgroundColorf color to UserDefaults.
    func saveBackgroundColorf() {
        saveColor(backgroundColorf, forKey: AppConstants.UserDefault.AppStorage.backgroundColorfKey)
    }
    /// Saves the taskTransparency setting to UserDefaults.
    func saveTaskTransparency() {
        UserDefaults.standard.set(taskTransparency, forKey: AppConstants.UserDefault.AppStorage.taskTransparencyKey)
    }

    // MARK: - Save Color Settings
    /// Saves the selected accent color to UserDefaults.
    func saveAccentColor() {
        saveColor(selectedAccentColor, forKey: AppConstants.UserDefault.AppStorage.accentColorKey)
    }
    
    // MARK: - AppLogoActivityItemSource Class
    class AppLogoActivityItemSource: NSObject, UIActivityItemSource {
        let url: URL

        init(url: URL) {
            self.url = url
        }

        func activityViewControllerPlaceholderItem(_ activityViewController: UIActivityViewController) -> Any {
            return url
        }

        func activityViewController(_ activityViewController: UIActivityViewController, itemForActivityType activityType: UIActivity.ActivityType?) -> Any? {
            return url
        }

        func activityViewControllerThumbnailImage(_ activityViewController: UIActivityViewController, suggestedSize size: CGSize) -> UIImage? {
            return UIImage(named: "EasyStride") // Use your asset name here
        }
    }

    // MARK: - Share the App
      /// Presents a share sheet to allow users to share the app link.
      /// - The function ensures the share sheet is presented using the top-most view controller.
      func shareApp() {
          // Define the app's URL
          guard let url = URL(string: "https://yourappurl.com") else {
              print("Error: Invalid app URL")
              return
          }
          
          let itemSource = AppLogoActivityItemSource(url: url)
          let activityViewController = UIActivityViewController(activityItems: [itemSource], applicationActivities: nil)
          
          // Ensure UIActivityViewController is presented on the top-most view controller
          if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
             let window = windowScene.windows.first,
             let rootViewController = window.rootViewController {
              
              DispatchQueue.main.async {
                  // Find the top-most view controller
                  var topController = rootViewController
                  while let presentedViewController = topController.presentedViewController {
                      topController = presentedViewController
                  }
                  
                  // Present the share sheet
                  topController.present(activityViewController, animated: true, completion: nil)
              }
          } else {
              print("Error: Unable to find active window scene")
          }
      }
    // MARK: - Delete Color Settings
    /// Deletes the stored accent color from UserDefaults.
    func deleteAccentColor() {
        UserDefaults.standard.removeObject(forKey: AppConstants.UserDefault.AppStorage.accentColorKey)
    }

    // MARK: - Delete Other Settings
    /// Deletes the stored in-app sound setting from UserDefaults.
    func deleteInAppSound() {
        UserDefaults.standard.removeObject(forKey: AppConstants.UserDefault.AppStorage.inAppSoundKey)
    }

    /// Deletes the stored in-app haptics sņtting from UserDefaults.
    func deleteInAppHaptics() {
        UserDefaults.standard.removeObject(forKey: AppConstants.UserDefault.AppStorage.inAppHapticsKey)
    }
    /// Deletes the stored in-app haptics sņtting from UserDefaults.
    func deleteWeeklyAutoScroll() {
        UserDefaults.standard.removeObject(forKey: AppConstants.UserDefault.AppStorage.isAutoScrollEnabled)
    }

    /// Deletes the stored layout setting from UserDefaults.
    func deleteSelectedLayout() {
        UserDefaults.standard.removeObject(forKey: AppConstants.UserDefault.AppStorage.selectedLayoutKey)
    }

    /// Deletes the stored background color setting from UserDefaults.
    func deleteSelectedBackgroundColor() {
        UserDefaults.standard.removeObject(forKey: AppConstants.UserDefault.AppStorage.selectedBackgroundColorKey)
    }
    
    /// Deletes the stored remove completed activities setting from UserDefaults.
    func deleteRemoveCompletedActivities() {
        UserDefaults.standard.removeObject(forKey: AppConstants.UserDefault.AppStorage.removeComplatedActivitiesKey)
    }
    
    /// Deletes the stored weekStart setting from UserDefaults.
    func deleteWeekStart() {
        UserDefaults.standard.removeObject(forKey: AppConstants.UserDefault.AppStorage.weekStartKey)
    }
    
    /// Deletes the stored strikeThroughOnComplete setting from UserDefaults.
    func deleteStrikeThroughOnComplete() {
        UserDefaults.standard.removeObject(forKey: AppConstants.UserDefault.AppStorage.strikeThroughOnCompleteKey)
    }
    
    /// Deletes the stored colorOfTheWeekEnd setting from UserDefaults.
    func deleteColorOfTheWeekEnd() {
        UserDefaults.standard.removeObject(forKey: AppConstants.UserDefault.AppStorage.colorOfTheWeekEndKey)
    }
    
    /// Deletes the stored changeBackgroundColorOnSwipe setting from UserDefaults.
    func deleteChangeBackgroundColorOnSwipe() {
        UserDefaults.standard.removeObject(forKey: AppConstants.UserDefault.AppStorage.changeBackgroundColorOnSwipeKey)
    }
	/// Deletes the stored backgroundColorf color from UserDefaults.
	func deleteBackgroundColorf() {
		UserDefaults.standard.removeObject(forKey: AppConstants.UserDefault.AppStorage.backgroundColorfKey)
	}
	/// Deletes the stored taskTransparency setting from UserDefaults.
	func deleteTaskTransparency() {
		UserDefaults.standard.removeObject(forKey: AppConstants.UserDefault.AppStorage.taskTransparencyKey)
	}

    
    func backgroundColor() -> ColorScheme? {
        switch selectedBackgroundColor {
        case .system:
            return nil
        case .light:
            return .light
        case .dark:
            return .dark
            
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

enum ColorSchemeOptions: String, CaseIterable, Identifiable {
	case light = "Light"
	case dark = "Dark"
	case system = "System"

	var id: String { self.rawValue }

	var colorScheme: ColorScheme? {
		switch self {
		case .light: return .light
		case .dark: return .dark
		case .system: return nil
		}
	}
}

// Note: Make sure the following keys are defined in AppConstants.UserDefault.AppStorage:
// - weekStartKey
// - darkeCircleBackgroundKey
// - changeBackgroundColorOnSwipeKey
// - swipeBackgroundColorForAllViewsKey
// - backgroundColorfKey
// - taskTransparencyKey

