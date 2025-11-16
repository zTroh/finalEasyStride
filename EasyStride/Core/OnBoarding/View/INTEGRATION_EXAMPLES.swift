//
//  INTEGRATION_EXAMPLES.swift
//  EasyStride - Code Examples
//
//  Created by Assistant on 11/15/25.
//

/*
 
 ╔══════════════════════════════════════════════════════════════════╗
 ║                   INTEGRATION EXAMPLES                            ║
 ║          Copy and paste these into your existing files           ║
 ╚══════════════════════════════════════════════════════════════════╝
 
 */

import SwiftUI

// MARK: - Example 1: App Entry Point
/*
 
 📁 File: EasyStrideApp.swift (or whatever your @main file is)
 
 */

/*
@main
struct EasyStrideApp: App {
    // Your existing setup
    var sharedModelContainer: ModelContainer = {
        // ... your container code
    }()
    
    var body: some Scene {
        WindowGroup {
            // ⭐ CHANGE FROM:
            // MainView()
            
            // ⭐ TO:
            OnboardingWrapperView()
                .environment(SettingViewModel())
                .environment(MainViewModel())
                .environment(HistoryViewModel(settingViewModel: SettingViewModel()))
                .modelContainer(sharedModelContainer)
        }
    }
}
*/

// MARK: - Example 2: Settings Integration
/*
 
 📁 File: SettingsView.swift (wherever your settings are)
 
 */

/*
struct SettingsView: View {
    var body: some View {
        List {
            // ... your existing settings sections
            
            // ⭐ ADD THIS SECTION:
            Section("Help & Support") {
                // Re-watch onboarding button
                OnboardingLauncherButton()
                
                // Your existing help guide
                NavigationLink {
                    HelpGuideView()
                } label: {
                    HStack {
                        Image(systemName: "book.fill")
                            .foregroundStyle(.green)
                        Text("Help Guide")
                    }
                }
                
                // Quick reference sheet
                NavigationLink {
                    QuickReferenceSheet()
                } label: {
                    HStack {
                        Image(systemName: "info.circle.fill")
                            .foregroundStyle(.blue)
                        Text("Quick Reference")
                    }
                }
            }
        }
    }
}
*/

// MARK: - Example 3: HomeView with Floating Help
/*
 
 📁 File: HomeView.swift
 
 Add floating help button to your home view:
 
 */

/*
struct HomeView: View {
    @Environment(SettingViewModel.self) private var settingVModel
    // ... your existing properties
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                // ... your existing content
            }
            .toolbar {
                // ... your existing toolbar items
            }
        }
        // ⭐ ADD THIS LINE:
        .floatingHelp(color: settingVModel.selectedAccentColor)
    }
}
*/

// MARK: - Example 4: HomeView with First-Time Tooltips
/*
 
 📁 File: HomeView.swift
 
 Add contextual tooltips that show once:
 
 */

/*
struct HomeView: View {
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                // ... your existing content
                
                // Your + button overlay
                .overlay(alignment: .bottomTrailing) {
                    CreateAllActivitiesViewHome(...)
                }
            }
        }
        // ⭐ ADD THIS LINE:
        .firstTimeTooltip(.addActivity)  // Shows tooltip for + button
    }
}
*/

// MARK: - Example 5: Status View with Tooltip
/*
 
 📁 File: HomeView.swift (where you show status)
 
 */

/*
var mainContent: some View {
    // Your existing status message view
    HeaderMessage(message: message, color: getTextColor(...))
        .transition(...)
        // ... your existing modifiers
        
        // ⭐ ADD THIS LINE:
        .firstTimeTooltip(.statusIndicator)  // Explains ✓ = ✕
}
*/

// MARK: - Example 6: Debug Menu (Testing)
/*
 
 📁 File: SettingsView.swift or a debug view
 
 Add during development to test onboarding:
 
 */

/*
#if DEBUG
Section("Debug") {
    Button("Reset Onboarding") {
        UserDefaults.standard.set(false, forKey: "hasCompletedOnboarding")
        // Restart app to see onboarding
    }
    .foregroundStyle(.red)
    
    Button("Reset Tooltips") {
        let manager = TooltipManager()
        manager.resetAllTooltips()
    }
    .foregroundStyle(.orange)
}
#endif
*/

// MARK: - Example 7: Manual Onboarding Trigger
/*
 
 If you want to control when onboarding shows manually:
 
 */

/*
struct YourView: View {
    @State private var showOnboarding = false
    @AppStorage("hasCompletedOnboarding") private var hasCompleted = false
    
    var body: some View {
        YourContent()
            .sheet(isPresented: $showOnboarding) {
                OnboardingFlowView(onComplete: {
                    hasCompleted = true
                    showOnboarding = false
                })
            }
            .onAppear {
                // Show on first launch
                if !hasCompleted {
                    showOnboarding = true
                }
            }
    }
}
*/

// MARK: - Example 8: Custom Help Button in Toolbar
/*
 
 📁 File: HomeView.swift or any view
 
 */

/*
.toolbar {
    ToolbarItem(placement: .topBarTrailing) {
        Button {
            // Show quick reference
            showQuickReference = true
        } label: {
            Image(systemName: "questionmark.circle")
                .foregroundStyle(settingVModel.selectedAccentColor)
        }
    }
}
.sheet(isPresented: $showQuickReference) {
    QuickReferenceSheet()
}
*/

// MARK: - Example 9: Conditional Onboarding
/*
 
 Show different onboarding based on user type:
 
 */

/*
struct SmartOnboardingWrapper: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompleted = false
    @AppStorage("isReturningUser") private var isReturning = false
    
    var body: some View {
        if !hasCompleted {
            if isReturning {
                // Show abbreviated onboarding for returning users
                QuickReferenceSheet()
            } else {
                // Show full onboarding for new users
                OnboardingFlowView(onComplete: {
                    hasCompleted = true
                })
            }
        } else {
            MainView()
        }
    }
}
*/

// MARK: - Example 10: Analytics Integration
/*
 
 Track onboarding engagement:
 
 */

/*
struct OnboardingFlowView: View {
    @State private var currentPage = 0
    
    var body: some View {
        // ... your existing content
            .onChange(of: currentPage) { oldValue, newValue in
                // Track page views
                Analytics.logEvent("onboarding_page_viewed", parameters: [
                    "page_number": newValue,
                    "page_name": pageNames[newValue]
                ])
            }
    }
    
    private let pageNames = [
        "welcome",
        "activities",
        "categories",
        "status_indicators",
        "get_started"
    ]
}
*/

// MARK: - Complete Integration Checklist

/*
 
 ✅ INTEGRATION CHECKLIST
 
 1. Basic Setup (Required):
    [ ] Add OnboardingWrapperView to app entry point
    [ ] Test first launch - onboarding shows?
    [ ] Test second launch - onboarding hidden?
 
 2. Settings Integration (Recommended):
    [ ] Add OnboardingLauncherButton to settings
    [ ] Test re-watching onboarding
    [ ] Add QuickReferenceSheet link
 
 3. In-App Help (Optional but Recommended):
    [ ] Add floating help button to HomeView
    [ ] Test quick reference sheet
 
 4. Tooltips (Optional):
    [ ] Add .firstTimeTooltip(.addActivity) to HomeView
    [ ] Add .firstTimeTooltip(.statusIndicator) to status view
    [ ] Test tooltip appearance (shows once)
    [ ] Test tooltip dismissal
 
 5. Testing:
    [ ] Delete app and reinstall - see onboarding?
    [ ] Complete onboarding - saves completion?
    [ ] Skip onboarding - works correctly?
    [ ] Re-watch from settings - launches properly?
    [ ] Tooltips show once - then never again?
 
 6. Polish:
    [ ] Verify status symbols match your design
    [ ] Test on different screen sizes
    [ ] Test dark/light mode
    [ ] Review all text content
    [ ] Customize colors if needed
 
 7. Before Shipping:
    [ ] Remove debug buttons (#if DEBUG wrappers)
    [ ] Test complete user journey
    [ ] Verify UserDefaults keys don't conflict
    [ ] Check accessibility
 
 */

// MARK: - Key UserDefaults Keys Used

/*
 
 The onboarding system uses these UserDefaults keys:
 
 - "hasCompletedOnboarding" - Main onboarding completion
 - "hasSeenAddActivityTooltip" - First time add button tooltip
 - "hasSeenStatusTooltip" - First time status indicator tooltip
 - "hasSeenCategoryTooltip" - First time category tooltip
 
 Make sure these don't conflict with your existing keys!
 
 */

// MARK: - Minimum Integration (Just 1 Line!)

/*
 
 The absolute minimum to get onboarding working:
 
 1. Change your app entry point:
 
    // FROM:
    MainView()
    
    // TO:
    OnboardingWrapperView()
 
 That's it! Everything else is optional enhancements.
 
 */

// MARK: - Preview All Components

struct OnboardingPreviewContainer: View {
    var body: some View {
        TabView {
            // Full flow
            OnboardingFlowView()
                .tabItem { Label("Full Flow", systemImage: "1.circle") }
            
            // Individual pages
            OnboardingWelcomePage()
                .tabItem { Label("Welcome", systemImage: "2.circle") }
            
            OnboardingStatusPage()
                .tabItem { Label("Status", systemImage: "3.circle") }
            
            // Quick reference
            QuickReferenceSheet()
                .tabItem { Label("Quick Ref", systemImage: "4.circle") }
        }
    }
}

#Preview("All Components") {
    OnboardingPreviewContainer()
}
