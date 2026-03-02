//
//  SettingsView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/21/24.
//

import SwiftUI
import UserNotifications
import SwiftData
import StoreKit

struct SettingsView: View {
    // MARK: - Environment and State Properties
    @AppStorage(
        AppConstants.UserDefault
            .AppStorage.notificationsEnabled) private var notificationsEnabled = false
    @Environment(SettingViewModel.self) private var settingsViewModel
    @Environment(HistoryViewModel.self) private var historyViewModel
    @Environment(MainViewModel.self) private var mainVModel
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.colorScheme) private var colorScheme

    // MARK: - Query
    @Query(filter: ActivityTaskModel.currentAndNextMonthPredicate()) private var activities: [ActivityTaskModel]
    // MARK: - Bindings

    // MARK: - State
    @State private var alert: AppAlert?
    // MARK: - Properties
    // MARK: - Body
    var body: some View {
        NavigationStack {
            List {
                appSection
                generalSection
                soundEffectsSection
                allTaskPersonalSection
                calendar
                supportSection
                supportEasyStrideSection
            }
            .listStyle(InsetGroupedListStyle())
            .safeAreaPadding(.top, 12)
            .navigationTitle("Settings")
            .customNavigationBarColor(titleColor: UIColor(settingsViewModel.selectedAccentColor))
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    SubNavigationCloseButtonView(presentationMode: presentationMode, enableVibration: settingsViewModel.inAppHaptics, color: settingsViewModel.selectedAccentColor)

                }
            }

        }
        .preferredColorScheme(settingsViewModel.backgroundColor())

    }
}

// MARK: - Subviews
extension SettingsView {
    func rescheduleAllNotifications() async {
        _ = UNUserNotificationCenter.current()
        for activity in activities {
			scheduleNotification(
				for: activity,
				title: activity.taskType ?? .routine
			)
        }
    }

    // MARK: - App Section
    /// Section for app-specific settings like removing ads.
    private var appSection: some View {
        VStack(spacing: AppConstants.Spacing.small) {
            SettingsActionButton(
                title: AppConstants.Titles.appName,
                iconName: "lightbulb",
                color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black,
                action: {}
            )
            SettingsActionButton(
                title: "Remove Ads",
                iconName: nil,
                color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black,
                action: {}
            )
            SettingsActionButton(
                title: "Already purchased?",
                iconName: nil,
                color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black,
                action: {}
            )
            SettingsActionButton(
                title: "Restore Purchase",
                iconName: nil,
                color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black,
                action: {}
            )
        }
    }

    // MARK: - General Section
    /// Section for general settings options.
    private var generalSection: some View {
        Section(header: Text("General")) {
            settingsLink(
                image: AppConstants.IconNames.paintbrush,
                title: "Appearance",
                destination: AppearanceView(settingModl: settingsViewModel)
            )
            HStack {
                SettingSectionIconView(iconName: notificationsEnabled ? AppConstants.IconNames.bell : AppConstants.IconNames.bellslash,color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black )
                DefaultTextView(title: "Notification",color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black )
                Spacer()
                Toggle("", isOn: Binding(
                    get: { notificationsEnabled },
                    set: { newValue in
                        Task {
                            let center = UNUserNotificationCenter.current()
                            let status = await center.notificationSettings()
                            switch status.authorizationStatus {
                                case .authorized, .provisional:
                                    notificationsEnabled = newValue

                                    if newValue {
                                        // ✅ User toggled notifications ON — reschedule all
                                        await rescheduleAllNotifications()
                                        print("Notifications re-enabled and rescheduled.")
                                    } else {
                                        // ❌ User toggled OFF — remove all
                                        center.removeAllPendingNotificationRequests()
                                        center.removeAllDeliveredNotifications()
                                        print("All notifications removed.")
                                    }

                                case .notDetermined:
                                    let granted = await requestNotificationPermission()
                                    notificationsEnabled = granted
                                    if granted {
                                        await rescheduleAllNotifications()
                                    }

                                default:
                                    showSettingsAlert()
                            }
                        }
                    }
                ))
                .labelsHidden()
            }
            settingsLink(
                image: AppConstants.IconNames.advanceGearshape,
                title: "Advance",
                destination: AdvanceSettingView(
                    settingModl: settingsViewModel,
                    mainVModel: mainVModel,
                    colorScheme: colorScheme
                )
            )
        }
        .reusableAlert($alert)
    }
    /// A section for toggling  Task  options.
    private var allTaskPersonalSection: some View {

        Section(header: Text("Task"),
                footer: DefaultTextView(title: "The options will change how all your tasks look and behave.",color: .gray)
        ) {
            Toggle(isOn: Binding<Bool>(
                get: { settingsViewModel.removeComplatedActivities },
                set: { newValue in
                    settingsViewModel.removeComplatedActivities = newValue
                    settingsViewModel.saveRemoveCompletedActivities() // ✅ persist immediately
                }
            )) {
                HStack {
                    SettingSectionIconView(iconName: AppConstants.IconNames.taskComplatedTask, color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black )

                    DefaultTextView(
                        title: "Remove completed tasks",
                        color: settingsViewModel.selectedBackgroundColor == .system
                        ? (colorScheme == .dark ? .white : .black)
                        : (settingsViewModel.backgroundColor() == .dark ? .white : .black)
                    )
                }
            }

            Toggle(isOn: Binding<Bool>(
                get: { settingsViewModel.activityStrikethrough },
                set: { newValue in
                    settingsViewModel.activityStrikethrough = newValue
                    settingsViewModel.saveStrikeThroughOnComplete() // ✅ persist immediately
                }
            )) {
                HStack {
                    SettingSectionIconView(
                        iconName: AppConstants.IconNames.Strikethrough,
                        color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel
                            .backgroundColor() == .dark ? .white : .black
                    )
                    DefaultTextView(
                        title: "Strikethrough completed tasks",
                        color: settingsViewModel.selectedBackgroundColor == .system
                        ? (colorScheme == .dark ? .white : .black)
                        : (settingsViewModel.backgroundColor() == .dark ? .white : .black)
                    )
                }
            }


			Toggle(isOn: Binding<Bool>(
	   get: { settingsViewModel.taskTransparency },
	   set: { newValue in
		   settingsViewModel.taskTransparency = newValue
		   settingsViewModel.saveTaskTransparency() // ✅ persist immediately
	   }
   )) {
	   HStack {
		   SettingSectionIconView(
			iconName: AppConstants.IconNames.transparency,
			   color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel
				   .backgroundColor() == .dark ? .white : .black
		   )
		   DefaultTextView(
			   title: "Transparency",
			   color: settingsViewModel.selectedBackgroundColor == .system
			   ? (colorScheme == .dark ? .white : .black)
			   : (settingsViewModel.backgroundColor() == .dark ? .white : .black)
		   )
	   }
   }
        }
    }
    /// A section for toggling sound and haptic feedback options.
    private var soundEffectsSection: some View {

        Section(header: Text("Sound effects"),
                footer: DefaultTextView(title: "Sounds & haptics might not play based on your system settings.",color: .gray)
        ) {
            Toggle(isOn: Binding<Bool>(
                get: { settingsViewModel.inAppSound },
                set: { settingsViewModel.inAppSound = $0 }
            )) {
                HStack {
                    SettingSectionIconView(iconName: AppConstants.IconNames.musicNote, color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black )

                    DefaultTextView(
                        title: "Sound",
                        color: settingsViewModel.selectedBackgroundColor == .system
                        ? (colorScheme == .dark ? .white : .black)
                        : (settingsViewModel.backgroundColor() == .dark ? .white : .black)
                    )
                }
            }
            .onChange(of: settingsViewModel.inAppSound) {
                settingsViewModel.saveInAppSound()
            }

            Toggle(isOn: Binding<Bool>(
                get: { settingsViewModel.inAppHaptics },
                set: { settingsViewModel.inAppHaptics = $0 }
            )) {
                HStack {
                    SettingSectionIconView(iconName: AppConstants.IconNames.iphoneRadiowaves, color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black )
                    DefaultTextView(
                        title: "Haptics",
                        color: settingsViewModel.selectedBackgroundColor == .system
                        ? (colorScheme == .dark ? .white : .black)
                        : (settingsViewModel.backgroundColor() == .dark ? .white : .black)
                    )
                }
            }
            .onChange(of: settingsViewModel.inAppHaptics) {
                settingsViewModel.saveInAppHaptics()
            }


        }
    }
    
    /// A section for toggling sound and haptic feedback options.
    private var calendar: some View {

        Section(header: Text("Calender"),
                footer: DefaultTextView(title: "Weekly calendar view will scroll automatically as you scroll through the days.",color: .gray)
        ) {
            Toggle(isOn: Binding<Bool>(
                get: { settingsViewModel.isAutoScrollEnabled },
                set: { settingsViewModel.isAutoScrollEnabled = $0 }
            )) {
                HStack {
                    SettingSectionIconView(
                        iconName: settingsViewModel.isAutoScrollEnabled ? AppConstants.IconNames.isAutoScrollOn : AppConstants.IconNames.isAutoScrollOff,
                        color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel
                            .backgroundColor() == .dark ? .white : .black
                    )

                    DefaultTextView(
                        title: "Auto-Scroll",
                        color: settingsViewModel.selectedBackgroundColor == .system
                        ? (colorScheme == .dark ? .white : .black)
                        : (settingsViewModel.backgroundColor() == .dark ? .white : .black)
                    )
                }
            }
            .onChange(of: settingsViewModel.isAutoScrollEnabled) {
                settingsViewModel.saveWeeklyAutoScroll()
            }
        }
    }

    // MARK: - Support Section
    /// Section for support-related links like feedback and help.
    private var supportSection: some View {
        Section(header: Text("Support")) {
            // ⭐ NEW: Re-watch onboarding tutorial
            OnboardingLauncherButton()
            
            settingsLink(
                image: AppConstants.IconNames.message,
                title: "Email Feedback",
                destination: FeedbackView(
                    settingModl: settingsViewModel,
                    colorScheme: colorScheme
                )
            )
            settingsLink(
                image: AppConstants.IconNames.questionmark,
                title: "Help",
                destination:  HelpGuideView()
            )
        }
    }

    // MARK: - Support Minical Section
    /// Section for additional support options like sharing the app and donations.
    private var supportEasyStrideSection: some View {
        Section {
            Button {
                settingsViewModel.shareApp()
            } label: {
                HStack {
                    SettingSectionIconView(iconName: AppConstants.IconNames.squarAarrowUp,color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black )
                    DefaultTextView(title: "Share EasyStride",color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black )
                    Spacer()
                    SettingSectionIconView(iconName: AppConstants.IconNames.chevronRight,color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black )
                }
            }
            Button {
                ReviewRequester.requestReviewOrOpenStore()
            } label: {
                HStack {
                    SettingSectionIconView(
                        iconName: AppConstants.IconNames.star,
                        color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel
                            .backgroundColor() == .dark ? .white : .black
                    )
                    DefaultTextView(title: "Rate & Review",color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black )
                    Spacer()
                    SettingSectionIconView(iconName: AppConstants.IconNames.chevronRight,color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black )
                }
            }
            //            settingsLink(
            //                image: AppConstants.IconNames.heart,
            //                title: "Donation",
            //                destination: DonationView(settingModl: settingsViewModel)
            //            )
        } header: {
            Text("Support EasyStride")
        } footer: {
            footer // Footer view containing additional information and actions
        }
    }

    // MARK: - Footer
    /// Footer view with additional information and actions.
    private var footer: some View {

        VStack(spacing: AppConstants.Spacing.small) {
            DefaultTextView(title: "little message to the user",color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black)
            DefaultTextView(title: "version 1.0",color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black)
            DefaultTextView(title: "Created by zlanny & Doubble",color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black )
            Divider()
            Link(destination: URL(string: "https://datatechmaestro.github.io/DTM/EasystridePrivacy.html")!) {
                DefaultTextView(title: "Terms and Conditions Privacy Policy", color: settingsViewModel.selectedAccentColor)
            }

        }


        .padding(.top, AppConstants.Spacing.large)
    }
    // MARK: - Footer for all tasks
    /// Footer view with additional information and actions.
    private var tasksFooter: some View {
        DefaultTextView(title: "This section helps you manage all your tasks and organize them into categories.",color: Color.secondary)
    }

    // MARK: - Settings Link
    /// Function to generate a settings link with an optional badge count.
    /// - Parameters:
    ///   - image: The name of the SF Symbol icon.
    ///   - title: The title of the settings option.
    ///   - destination: The destination view when the link is tapped.
    /// - Returns: A view representing a settings link.
    private func settingsLink<Destination: View>(image: String, title: String, destination: Destination) -> some View {
        HStack {
            SettingSectionIconView(iconName: image, color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black )
            DefaultTextView(title: title, color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black )
            Spacer()

            SettingSectionIconView(iconName: AppConstants.IconNames.chevronRight, color: settingsViewModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingsViewModel.backgroundColor() == .dark ? .white : .black )
        }
        .contentShape(Rectangle()) // Ensure the whole row is tappable
        .background(
            NavigationLink(destination: destination) {
                EmptyView()
            }
                .opacity(0) // Hide the NavigationLink but keep it functional
        )
    }
    // MARK: - Show Custom Alert Using Your ReusableAlert
    private func showSettingsAlert() {
        alert = AppAlert(title: "Enable Notifications", message: "To receive reminders, enable notifications in Settings.", cancelText: "Cancel", actionText: "Go to Settings", action: {
            openAppSettings()
        })
    }

    // MARK: - SettingsActionButton Subview
    private struct SettingsActionButton: View {
        let title: String
        let iconName: String?
        let color: Color
        let action: () -> Void

        var body: some View {
            Button(action: action) {
                HStack {
                    if let icon = iconName {
                        SettingSectionIconView(iconName: icon, color: color)
                    }
                    DefaultTextView(title: title, color: color)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity )
            .padding(AppConstants.Padding.small)
        }
    }
}
func requestNotificationPermission() async -> Bool {
    do {
        return try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
    } catch {
        print("❌ Error requesting notification permissions: \(error)")
        return false
    }
}

extension UNUserNotificationCenter {
    func notificationSettings() async -> UNNotificationSettings {
        await withCheckedContinuation { continuation in
            self.getNotificationSettings { settings in
                continuation.resume(returning: settings)
            }
        }
    }
}

func openAppSettings() {
    if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
        UIApplication.shared.open(settingsURL)
    }
}


#Preview {

    SettingsView()
        .environment(SettingViewModel())
        .environment(HistoryViewModel(settingViewModel: SettingViewModel()))
        .preferredColorScheme(.dark)

}
