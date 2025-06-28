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
        .onAppear { updateTabBarAppearance() } // ✅ Apply Initial Color
        .onChange(of: settingVModel.selectedBackgroundColor) { updateTabBarAppearance()} // ✅ Update when color changes
    }
    // MARK: - Function to Update Tab Bar Appearance
    private func updateTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.backgroundColor = settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .black : .white : settingVModel.backgroundColor() == .dark ? .black : .white
        
        // Customize icon and text colors
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor(settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black)]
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
