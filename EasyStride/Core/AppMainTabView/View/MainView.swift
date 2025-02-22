//
//  MainView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 11/17/24.
//

import SwiftUI

struct MainView: View {
    @State private var selection = 0
    init() {
        let appearance = UITabBarAppearance()
           
           // 🎨 Change Tab Bar Background Color
           appearance.backgroundColor = UIColor(Color.black) // Adjust the color
           
           // 🎨 Change Unselected Item Color
           appearance.stackedLayoutAppearance.normal.iconColor = UIColor.white
           appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor.white]
           
           // 🎨 Change Selected Item Color
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color(AppConstants.Colors.appMain))
           appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(Color(AppConstants.Colors.appMain))]
           
           // Apply appearance
           UITabBar.appearance().standardAppearance = appearance
           UITabBar.appearance().scrollEdgeAppearance = appearance
        }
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
    }
}

#Preview {
    MainView()
}
