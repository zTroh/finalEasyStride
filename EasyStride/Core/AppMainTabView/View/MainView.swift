//
//  MainView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 11/17/24.
//

import SwiftUI

struct MainView: View {
    @State private var selection = 0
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
