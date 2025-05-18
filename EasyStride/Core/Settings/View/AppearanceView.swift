import SwiftUI

// MARK: - AppearanceView
/// A view that allows users to customize the appearance of the app, including accent colors, sounds, and layout options.
struct AppearanceView: View {
    @Bindable var settingModl: SettingViewModel
    @Environment(\.colorScheme) private var colorScheme // Environment property for detecting color scheme (light/dark mode)
    @Environment(\.presentationMode) private var presentationMode // Presentation mode environment to handle view dismissal
    var body: some View {
        ScrollView {
        VStack(alignment: .leading) {
            // App Color Section
            colorSection
            
            // Sound Effects Section
            soundEffectsSection
            
            // Language Section
            languageSection
            
            // Background Color Section
            backgroundColorSection
        }
        .navigationBarTitle("Appearance")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .customNavigationBarColor(titleColor: UIColor(settingModl.selectedAccentColor))
        .toolbar {
                   ToolbarItem(placement: .navigationBarLeading) {
                       CustomBackButtonView(title: "Go Back", color: .red) // ✅ Custom Button
                   }
               }
               .enableSwipeBack() // ✅ Enable Swipe-to-Go-Back
    }
        .padding()
    }
}

// MARK: - Subviews
extension AppearanceView {
    /// A section for selecting the accent color and status icon colors.
    private var colorSection: some View {
        Section(header: Text("ACCENT COLOR")) {
            GroupBox {
                HStack(spacing: AppConstants.Spacing.small) {
                    ColorPicker(selection: $settingModl.selectedAccentColor) {
                        SelectColorView(color: $settingModl.selectedAccentColor)
                    }
                }
                .frame(maxWidth: .infinity)
                .onChange(of: settingModl.selectedAccentColor) { 
                    settingModl.saveAccentColor()
                }
            }
        }
    }
    
    /// A section for toggling sound and haptic feedback options.
    private var soundEffectsSection: some View {
        Section(header: Text("SOUNDS EFFECTS"),
                footer: MidStringView(title: "Sounds & haptics might not play based on your system settings.",color: settingModl.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingModl.backgroundColor() == .dark ? .white : .black )
        ) {
            GroupBox {
                Toggle(isOn: $settingModl.inAppSound) {
                    HStack {
                        SettingSectionIconView(iconName: AppConstants.IconNames.musicNote,color: settingModl.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingModl.backgroundColor() == .dark ? .white : .black )
                        MidStringView(title: "Sound",color: settingModl.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingModl.backgroundColor() == .dark ? .white : .black )
                    }
                }
                .toggleStyle(CustomToggleStyle(onTintColor: UIColor.systemGreen, thumbColor: UIColor(settingModl.selectedAccentColor)))
                .onChange(of: settingModl.inAppSound) {
                    settingModl.saveInAppSound()
                }
                
                Toggle(isOn: $settingModl.inAppHaptics) {
                    HStack {
                        SettingSectionIconView(iconName: AppConstants.IconNames.iphoneRadiowaves,color: settingModl.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingModl.backgroundColor() == .dark ? .white : .black )
                        MidStringView(title: "Haptics",color: settingModl.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingModl.backgroundColor() == .dark ? .white : .black)
                    }
                }
                .toggleStyle(CustomToggleStyle(onTintColor: UIColor.systemGreen, thumbColor: UIColor(settingModl.selectedAccentColor)))
                .onChange(of: settingModl.inAppHaptics) {
                    settingModl.saveInAppHaptics()
                }
            }
        }
    }
    
    /// A section placeholder for language settings.
    private var languageSection: some View {
        GroupBox {
            HStack {
                SettingSectionIconView(iconName: AppConstants.IconNames.bubbleExclamationmark,color: settingModl.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingModl.backgroundColor() == .dark ? .white : .black )
                MidStringView(title: "Language",color: settingModl.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingModl.backgroundColor() == .dark ? .white : .black )
                Spacer()
                SettingSectionIconView(iconName: AppConstants.IconNames.chevronRight,color: settingModl.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingModl.backgroundColor() == .dark ? .white : .black )
            }
        }
    }
    
    /// A section for selecting the background color.
    private var backgroundColorSection: some View {
        Section(header: Text("APPEARANCE")) {
            GroupBox {
                HStack {
                    ForEach(ColorSchemeOption.allCases, id: \.self) { bgColor in
                        BackgroundColorButton(colorName: bgColor, isSelected: bgColor == settingModl.selectedBackgroundColor) {
                            settingModl.selectedBackgroundColor = bgColor
                            settingModl.saveSelectedBackgroundColor()
                        }
                    }
                }
            }
        }
    }
    
}

// MARK: - LayoutButton
/// A button for selecting a layout option.
struct LayoutButton: View {
    var layout: String
    var isSelected: Bool
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(layout)
                .font(.headline)
                .foregroundColor(isSelected ? .primary : .gray)
                .frame(maxWidth: .infinity)
                .padding()
                .background(isSelected ? Color.primary.opacity(0.2) : Color.clear)
                .cornerRadius(AppConstants.Sizes.cornerRadius)
        }
    }
}

// MARK: - BackgroundColorButton
/// A button for selecting a background color option.
struct BackgroundColorButton: View {
    var colorName: ColorSchemeOption
    var isSelected: Bool
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack {
                iconForColorName(colorName)
                MidStringView(title: colorName.rawValue,color: colorName == .dark ? .black : .white )
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isSelected ? Color.primary.opacity(0.2) : Color.clear)
            .cornerRadius(AppConstants.Sizes.cornerRadius)
        }
    }
    
    private func iconForColorName(_ colorName: ColorSchemeOption) -> some View {
        switch colorName {
        case .system:
            return SettingSectionIconView(iconName: "circle.lefthalf.filled",color: colorName == .dark ? .white : .black )
        case .light:
            return SettingSectionIconView(iconName: "sun.max.fill",color: colorName == .dark ? .white : .black )
        case .dark:
            return SettingSectionIconView(iconName: "moon.fill",color: colorName == .dark ? .white : .black )
        }
    }
}

