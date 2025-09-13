import SwiftUI

// MARK: - AppearanceView
/// A view that allows users to customize the appearance of the app, including accent colors, sounds, and layout options.
struct AppearanceView: View {
    @Bindable var settingModl: SettingViewModel
    @Environment(\.colorScheme) private var colorScheme // Environment property for detecting color scheme (light/dark mode)
    @Environment(\.presentationMode) private var presentationMode // Presentation mode environment to handle view dismissal
    var body: some View {
        List {
            // App Color Section
            colorSection

            // Background Color Section
            backgroundColorSection

        }
        .listStyle(InsetGroupedListStyle())
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarTitle("Appearance")
        .customNavigationBarColor(titleColor: UIColor(settingModl.selectedAccentColor))
        .enableSwipeBack() // ✅ Enable Swipe-to-Go-Back
    }
}

// MARK: - Subviews
extension AppearanceView {
    /// A section for selecting the accent color and status icon colors.
    private var colorSection: some View {
        Section(header: Text("Accent color")) {
            HStack(spacing: AppConstants.Spacing.small) {
                ColorPicker(selection: $settingModl.selectedAccentColor) {
                    SelectColorView(color: $settingModl.selectedAccentColor, enableVibrationFeedback: settingModl.inAppHaptics)
                }
            }
            .frame(maxWidth: .infinity)
            .onChange(of: settingModl.selectedAccentColor) {
                settingModl.saveAccentColor()
            }

        }
    }

    /// A section for selecting the background color.
    private var backgroundColorSection: some View {
        Section(header: Text("Appearance")) {
            GroupBox {
                HStack {
                    ForEach(ColorSchemeOption.allCases, id: \.self) { bgColor in
                        BackgroundColorButton(
                            colorName: bgColor,
                            isSelected: bgColor == settingModl.selectedBackgroundColor,
                            color: settingModl.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingModl.backgroundColor() == .dark ? .white : .black
                        ) {
                            settingModl.selectedBackgroundColor = bgColor
                            settingModl.saveSelectedBackgroundColor()
                        }
                    }
                }
            }
        }
    }

}


// MARK: - BackgroundColorButton
/// A button for selecting a background color option.
struct BackgroundColorButton: View {
    var colorName: ColorSchemeOption
    var isSelected: Bool
    var color: Color
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack {
                iconForColorName(colorName)
                DefaultTextView(title: colorName.rawValue,color: color)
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
                return MainIconView(iconName: "circle.lefthalf.filled",color: color )
            case .light:
                return MainIconView(iconName: "sun.max.fill",color: color)
            case .dark:
                return MainIconView(iconName: "moon.fill",color: color)
        }
    }
}

