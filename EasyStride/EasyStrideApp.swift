//
//  EasyStrideApp.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

import SwiftUI
import SwiftData

@main
struct EasyStrideApp: App {
    // MARK: - Persistence Controller
    /// Shared instance of the persistence controller for Core Data management.
//    let persistenceController = PersistenceController.shared
    @State private var settingsViewModel = SettingViewModel()
    @State private var historyVModel = HistoryViewModel()
    @AppStorage(AppConstants.UserDefault.AppStorage.hasSeenOnboarding) var hasSeenOnboarding: Bool = false
    @State private var testing = false
    @State private var viewVisible = true
    var body: some Scene {
        WindowGroup {
            Group {
                if viewVisible {
                    LaunchScreenAnimationView(viewVisible: $viewVisible)
                } else {
                    if hasSeenOnboarding {
                            MainView()
                                .environment(historyVModel)
                                .environment(settingsViewModel) // Inject settings view model
                                
                            
                    } else {
                        OnboardingView(testing: $testing)
                    }
                }
            }
            .modelContainer(for: [EasyStride.self,ReminderDataModel.self,RoutineDataModel.self ])
            .preferredColorScheme(.dark)
        }
        
    }
}
