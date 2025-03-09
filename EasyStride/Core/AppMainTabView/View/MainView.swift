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
    var body: some View {
        TabView(selection: $selection) {
                    SettingsView()
                        .tabItem {
                            Label("Settings", systemImage: AppConstants.IconNames.settings)
                        }
                        .tag(3)

                    ContentUnavailableView(
                        "REWARDS",
                        systemImage: AppConstants.IconNames.awards,
                        description: Text("Your daily log is being saved so when this feature is available you can receive your rightful rewards. Thanks for your patience.")
                    )
                    .tabItem {
                        Label("Awards", systemImage: AppConstants.IconNames.awards)
                    }
                    .tag(2)

                    HomeView()
                        .tabItem {
                            Label("Today", systemImage: AppConstants.IconNames.today)
                        }
                        .tag(0)

                    HistoryView()
                        .tabItem {
                            Label("Calendar", systemImage: AppConstants.IconNames.insights)
                        }
                        .tag(1)
                }
        .onAppear { updateTabBarAppearance() } // ✅ Apply Initial Color
        .onChange(of: settingVModel.selectedBackgroundColor) { updateTabBarAppearance()} // ✅ Update when color changes
    }
    // MARK: - Function to Update Tab Bar Appearance
      private func updateTabBarAppearance() {
          let appearance = UITabBarAppearance()
          appearance.backgroundColor = settingVModel.backgroundColor() == .dark ? .black : .white

          // Customize icon and text colors
          appearance.stackedLayoutAppearance.normal.iconColor = UIColor(settingVModel.backgroundColor() == .dark ? .white : .black)
          appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor(settingVModel.backgroundColor() == .dark ? .white : .black)]
          appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color(AppConstants.Colors.appMain))
          appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(Color(AppConstants.Colors.appMain))]

          // Apply to all tab bar appearances
          UITabBar.appearance().standardAppearance = appearance
          UITabBar.appearance().scrollEdgeAppearance = appearance
          
      }
  }



#Preview {
    MainView()
}
