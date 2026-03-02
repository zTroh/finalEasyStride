//
//  ONBOARDING_INTEGRATION_GUIDE.md
//  EasyStride Onboarding Integration
//
//  Created by Assistant on 11/15/25.
//

# EasyStride Onboarding Integration Guide

## 📱 What I've Created

I've built a complete onboarding experience for your EasyStride app with 5 pages:

### Page 1: Welcome
- App introduction with animated icon
- Key features overview
- Sets the tone for the app

### Page 2: Adding Activities
- Explains the three activity types:
  - **Routine** (Green) - Recurring activities
  - **Reminder** (Purple) - One-time activities
  - **Spontaneous** (Yellow) - Unplanned completed activities
- Shows how to add new activities

### Page 3: Categories
- Explains category organization
- Shows example categories (Health, Work, Home)
- Step-by-step guide to creating categories

### Page 4: Daily Status Indicators ⭐ (Your requested feature)
- **✓ (Checkmark)** - All activities completed
- **= (Equal)** - Some activities completed
- **✕ (X mark)** - No activities completed
- Interactive cards users can tap to see selection
- Pro tip about home screen messages

### Page 5: Get Started
- Final encouragement
- Quick tips summary
- "Get Started" button

## 🔧 How to Integrate

### Option 1: Full Integration (Recommended)
Replace your app entry point to use the wrapper:

```swift
// In your App file (e.g., EasyStrideApp.swift)
@main
struct EasyStrideApp: App {
    var body: some Scene {
        WindowGroup {
            OnboardingWrapperView()  // ← Use this instead of MainView()
                .environment(SettingViewModel())
                .environment(MainViewModel())
                .environment(HistoryViewModel(settingViewModel: SettingViewModel()))
                .modelContainer(yourModelContainer)
        }
    }
}
```

### Option 2: Manual Control
If you want more control over when onboarding shows:

```swift
struct YourRootView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var showOnboarding = false
    
    var body: some View {
        MainView()
            .sheet(isPresented: $showOnboarding) {
                OnboardingFlowView(onComplete: {
                    hasCompletedOnboarding = true
                    showOnboarding = false
                })
            }
            .onAppear {
                if !hasCompletedOnboarding {
                    showOnboarding = true
                }
            }
    }
}
```

### Option 3: Add to Settings
Let users re-watch the tutorial anytime by adding this to your settings:

```swift
// In SettingsView or HelpGuideView
Section("Help") {
    OnboardingLauncherButton()
    
    // Your existing help options...
    NavigationLink {
        HelpGuideView()
    } label: {
        Label("Help Guide", systemImage: "questionmark.circle")
    }
}
```

## 🎨 Customization

### Change Colors
The onboarding uses a blue/purple gradient theme. To match your app's accent color:

```swift
// In OnboardingFlowView.swift, change:
LinearGradient(
    colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.3)],  // ← Change these
    startPoint: .topLeading,
    endPoint: .bottomTrailing
)
```

### Modify Content
All text content is easily editable. Each page is a separate struct:
- `OnboardingWelcomePage`
- `OnboardingAddActivityPage`
- `OnboardingCategoryPage`
- `OnboardingStatusPage`
- `OnboardingFinalPage`

### Add/Remove Pages
Adjust `totalPages` constant in `OnboardingFlowView`:

```swift
private let totalPages = 5  // Change this number
```

Then add or remove pages from the `TabView`.

## 🧪 Testing

### Test First Launch
To reset and see onboarding again:

```swift
// In your app or view, temporarily add:
Button("Reset Onboarding") {
    UserDefaults.standard.set(false, forKey: "hasCompletedOnboarding")
}
```

Or manually delete app from simulator/device to reset UserDefaults.

### Preview Individual Pages
Each page has its own preview:

```swift
#Preview {
    OnboardingStatusPage()  // Preview just the status page
}
```

## 📋 File Structure

```
EasyStride/
├── OnboardingFlowView.swift          // Main onboarding flow
├── OnboardingWrapperView.swift       // Wrapper to show on first launch
└── OnboardingLauncherButton.swift    // Button for settings
```

## ✨ Features

### Built-in Features:
- ✅ Progress indicators at top
- ✅ Back/Next navigation
- ✅ Skip option on last page
- ✅ Smooth animations
- ✅ Dark mode optimized
- ✅ Interactive elements (tap status cards)
- ✅ Persists completion state
- ✅ Can be re-shown from settings

### Accessibility:
- All icons are decorative (not announced by VoiceOver)
- Clear, readable text
- Good contrast ratios
- Semantic structure

## 🚀 Quick Start

1. **Add the files** - Already created in your project
2. **Update your App file** - Use `OnboardingWrapperView()` instead of `MainView()`
3. **Test it** - Delete app and reinstall to see onboarding
4. **Optionally add to settings** - Use `OnboardingLauncherButton()`

## 💡 Pro Tips

### For Users Who Skip
Some users will skip onboarding. Make sure:
- Your UI is intuitive without onboarding
- Help is easily accessible (you already have `HelpGuideView`)
- The `OnboardingLauncherButton` is in settings

### Analytics (Optional)
Track which pages users view most:

```swift
// Add to each page's onAppear:
.onAppear {
    // Your analytics code
    print("User viewed: Onboarding Page 1")
}
```

### A/B Testing
Create multiple onboarding variants:
```swift
@AppStorage("onboardingVariant") private var variant = "A"

if variant == "A" {
    OnboardingFlowView()
} else {
    AlternativeOnboardingView()
}
```

## 🎯 What Users Will Learn

After completing the onboarding, users will understand:

1. ✅ How to add three types of activities (Routine, Reminder, Spontaneous)
2. ✅ How to create and use categories
3. ✅ What the check ✓, equal =, and X ✕ symbols mean
4. ✅ How to mark their daily progress
5. ✅ Where to find key features

This addresses all three of your original requirements! 🎉

## Need Help?

The onboarding is fully self-contained and uses only SwiftUI. No external dependencies needed.
All components are reusable and well-documented with comments.
