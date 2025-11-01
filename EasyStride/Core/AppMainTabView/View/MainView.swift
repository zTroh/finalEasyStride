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
    }
}

#Preview {
    MainView()
}
