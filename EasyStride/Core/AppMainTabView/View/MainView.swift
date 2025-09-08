//
//  MainView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 11/17/24.
//

import SwiftUI

struct MainView: View {
    @State private var selection = 0
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(\.colorScheme) private var colorScheme: ColorScheme

    // A key that changes whenever the effective scheme changes to force TabView rebuild.
    private var effectiveSchemeKey: String {
        let effectiveScheme: ColorScheme = {
            if settingVModel.selectedBackgroundColor == .system {
                return colorScheme
            } else {
                return settingVModel.backgroundColor() ?? colorScheme
            }
        }()
        return effectiveScheme == .dark ? "dark" : "light"
    }

    var body: some View {
        TabView(selection: $selection) {

            ContentUnavailableView(
                "REWARDS",
                systemImage: AppConstants.IconNames.awards,
                description: Text("Your daily log is being saved so when this feature is available you can receive your rightful rewards. Thanks for your patience.")
            )
            .tabItem {
                Label("Awards", systemImage: AppConstants.IconNames.awards)
            }
            .tag(3)

            SectionTaskView()
                .tabItem {
                    Label("Tasks", systemImage: AppConstants.IconNames.allTasks)
                }
                .tag(2)

            HomeView()
                .tabItem {
                    Label("Today", systemImage: AppConstants.IconNames.today)
                }
                .tag(0)

            CalendarMainView()
                .tabItem {
                    Label("Calendar", systemImage: AppConstants.IconNames.insights)
                }
                .tag(1)
        }
        // Force the TabView (and its UITabBar) to be recreated when effective scheme changes.
        .id(effectiveSchemeKey)
        .onAppear { updateTabBarAppearance() } // Apply Initial Color
        // iOS 17+ onChange with zero-parameter action closure
        .onChange(of: settingVModel.selectedBackgroundColor) {
            updateTabBarAppearance()
        } // Update when manual color changes
        .onChange(of: colorScheme) {
            updateTabBarAppearance()
        } // Update when system scheme changes
    }

    // MARK: - Function to Update Tab Bar Appearance
    private func updateTabBarAppearance() {
        let appearance = UITabBarAppearance()

        // Resolve effective scheme (system or manual)
        let effectiveScheme: ColorScheme = {
            if settingVModel.selectedBackgroundColor == .system {
                return colorScheme
            } else {
                return settingVModel.backgroundColor() ?? colorScheme
            }
        }()

        // Background
        appearance.backgroundColor = (effectiveScheme == .dark) ? .black : .white

        // Icon and text colors
        let normalUIColor = UIColor(effectiveScheme == .dark ? .white : .black)
        appearance.stackedLayoutAppearance.normal.iconColor = normalUIColor
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: normalUIColor]

        let selectedUIColor = UIColor(Color(AppConstants.Colors.appMain))
        appearance.stackedLayoutAppearance.selected.iconColor = selectedUIColor
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: selectedUIColor]

        // Apply globally (affects future instances)
        let tabBarProxy = UITabBar.appearance()
        tabBarProxy.standardAppearance = appearance
        tabBarProxy.scrollEdgeAppearance = appearance

        // Also apply to the currently visible UITabBar (so we don't need a full rebuild)
        if let currentTabBar = currentVisibleTabBar() {
            currentTabBar.standardAppearance = appearance
            currentTabBar.scrollEdgeAppearance = appearance
            currentTabBar.setNeedsLayout()
            currentTabBar.layoutIfNeeded()
        }
    }

    // Finds the UITabBar currently on screen (if any)
    private func currentVisibleTabBar() -> UITabBar? {
        guard
            let scene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState == .foregroundActive }),
            let window = scene.windows.first(where: { $0.isKeyWindow }),
            let tabBar = findTabBar(in: window)
        else {
            return nil
        }
        return tabBar
    }

    private func findTabBar(in view: UIView) -> UITabBar? {
        if let tabBar = view as? UITabBar { return tabBar }
        for subview in view.subviews {
            if let found = findTabBar(in: subview) {
                return found
            }
        }
        return nil
    }
}

#Preview {
    MainView()
}
