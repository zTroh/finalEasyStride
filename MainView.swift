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
        TabView(selection: $selection){
            Tab("Settings", systemImage: AppConstants.IconNames.settings,value: 3) {
                ContentUnavailableView("Settings", systemImage: AppConstants.IconNames.settings, description: Text("Cooming soon!"))
            }
            
            Tab("Awards", systemImage: AppConstants.IconNames.awards,value: 2) {
                ContentUnavailableView("REWARDS", systemImage: AppConstants.IconNames.awards, description: Text("Your daily log is being save so when this feature is available you can receive youre reightful rewards. Thanks for Patience"))
            }
            
            Tab("Today", systemImage: AppConstants.IconNames.today,value: 0) {
                HomeView()
            }
            
            Tab("Calendar", systemImage: AppConstants.IconNames.insights,value: 1) {
                HistoryView()
            }
            
        }
    }
}

#Preview {
    MainView()
}
