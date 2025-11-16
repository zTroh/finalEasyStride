//
//  ONBOARDING_ARCHITECTURE.md
//  EasyStride - System Architecture
//
//  Created by Assistant on 11/15/25.
//

# 🏗️ Onboarding System Architecture

## System Overview

```
┌─────────────────────────────────────────────────────────────┐
│                      User's First Launch                      │
└───────────────────────────┬─────────────────────────────────┘
                            │
                            ↓
                 ┌──────────────────────┐
                 │ OnboardingWrapperView │
                 │  (checks UserDefaults) │
                 └──────────┬───────────┘
                            │
              ┌─────────────┴─────────────┐
              │                           │
         Not Completed                Completed
              │                           │
              ↓                           ↓
    ┌──────────────────┐         ┌──────────────┐
    │ OnboardingFlowView│         │   MainView   │
    │   (5 pages)       │         │  (your app)  │
    └────────┬──────────┘         └──────────────┘
             │
             ↓
    ┌────────────────┐
    │ User completes │
    │   or skips     │
    └────────┬───────┘
             │
             ↓
    ┌─────────────────────┐
    │ Save to UserDefaults│
    │ "hasCompletedOnboarding" │
    └─────────┬───────────┘
              │
              ↓
    ┌──────────────────┐
    │    MainView      │
    │   (your app)     │
    └──────────────────┘
```

## Component Hierarchy

```
EasyStrideApp (@main)
    │
    └── OnboardingWrapperView
            │
            ├── (First Launch) OnboardingFlowView
            │       │
            │       ├── Page 1: OnboardingWelcomePage
            │       ├── Page 2: OnboardingAddActivityPage
            │       ├── Page 3: OnboardingCategoryPage
            │       ├── Page 4: OnboardingStatusPage ⭐
            │       └── Page 5: OnboardingFinalPage
            │
            └── (Subsequent) MainView
                    │
                    ├── HomeView
                    │     ├── (.floatingHelp) FloatingHelpButton
                    │     └── (.firstTimeTooltip) AddActivityTooltip
                    │
                    ├── SectionTaskView
                    │
                    ├── CalendarMainView
                    │
                    └── SettingsView
                            └── OnboardingLauncherButton
                                    └── (Sheet) OnboardingFlowView
```

## Data Flow

```
┌─────────────────┐
│  UserDefaults   │
└────────┬────────┘
         │
         ├── hasCompletedOnboarding: Bool
         ├── hasSeenAddActivityTooltip: Bool
         ├── hasSeenStatusTooltip: Bool
         └── hasSeenCategoryTooltip: Bool
                │
                ↓
         ┌──────────────┐
         │ TooltipManager│
         │  (@Observable) │
         └──────┬─────────┘
                │
                ↓
         Show/Hide Tooltips
```

## User Journey Map

```
┌─────────────┐
│ Download App │
└──────┬──────┘
       │
       ↓
┌─────────────┐      ┌─────────────────┐
│ First Launch│─────→│ See Onboarding  │
└──────┬──────┘      │   (5 pages)     │
       │             └────────┬─────────┘
       │                      │
       │             ┌────────┴─────────┐
       │             │                   │
       │          Complete            Skip
       │             │                   │
       │             └────────┬──────────┘
       │                      │
       ↓                      ↓
┌─────────────┐      ┌─────────────────┐
│ Use App     │◄─────│ Enter Main App   │
└──────┬──────┘      └─────────────────┘
       │
       │  (First time actions)
       │
       ├──→ See Add Activity Tooltip (once)
       ├──→ See Status Tooltip (once)
       └──→ See Category Tooltip (once)
              │
              ↓
       ┌─────────────────┐
       │  Need Help?     │
       │  Tap ? button   │
       └────────┬────────┘
                │
       ┌────────┴─────────┐
       │                   │
   Quick Reference    Re-watch Tutorial
       │                   │
       ↓                   ↓
┌──────────────┐   ┌─────────────────┐
│ Sheet with   │   │ OnboardingFlowView│
│ key concepts │   │ (full 5 pages)   │
└──────────────┘   └─────────────────┘
```

## File Dependencies

```
OnboardingFlowView.swift
    ├── Uses: AppConstants.Colors.*
    │         AppConstants.IconNames.*
    │         Status enum
    │
    ├── No dependencies on ViewModels
    └── Self-contained views

OnboardingWrapperView.swift
    ├── Imports: OnboardingFlowView
    ├── Imports: MainView
    └── Uses: @AppStorage

OnboardingLauncherButton.swift
    └── Imports: OnboardingFlowView

QuickReferenceSheet.swift
    ├── Imports: OnboardingFlowView
    ├── Imports: HelpGuideView
    └── Uses: AppConstants.*

FirstTimeTooltips.swift
    ├── Independent TooltipManager
    └── No external dependencies
```

## State Management

```
┌──────────────────────────────────────┐
│         OnboardingFlowView           │
│                                      │
│  @State currentPage: Int             │◄─── User taps Next/Back
│  @AppStorage hasCompletedOnboarding │◄─── Persists completion
│  @Environment(\.dismiss)             │◄─── Close sheet
└──────────────────────────────────────┘

┌──────────────────────────────────────┐
│          TooltipManager              │
│                                      │
│  @Observable class                   │
│  hasSeenAddActivityTooltip: Bool     │◄─── UserDefaults
│  hasSeenStatusTooltip: Bool          │◄─── UserDefaults
│  hasSeenCategoryTooltip: Bool        │◄─── UserDefaults
└──────────────────────────────────────┘

┌──────────────────────────────────────┐
│        FloatingHelpButton            │
│                                      │
│  @State showQuickReference: Bool     │◄─── Local sheet state
└──────────────────────────────────────┘
```

## Integration Points

### 1. App Entry Point
```swift
@main
struct EasyStrideApp: App {
    var body: some Scene {
        WindowGroup {
            OnboardingWrapperView()  // ← Integration point #1
        }
    }
}
```

### 2. Settings Screen
```swift
struct SettingsView: View {
    var body: some View {
        List {
            Section("Help") {
                OnboardingLauncherButton()  // ← Integration point #2
            }
        }
    }
}
```

### 3. Home Screen (Optional)
```swift
struct HomeView: View {
    var body: some View {
        YourContent()
            .floatingHelp()                    // ← Integration point #3
            .firstTimeTooltip(.addActivity)    // ← Integration point #4
    }
}
```

## Screen Flow Diagram

```
┌────────────────────────────────────────────────────────┐
│                    OnboardingFlowView                   │
│                                                        │
│  ┌──────────────────────────────────────────────────┐ │
│  │ ●●○○○  Progress Indicators                       │ │
│  └──────────────────────────────────────────────────┘ │
│                                                        │
│  ┌──────────────────────────────────────────────────┐ │
│  │                                                   │ │
│  │             [TabView with Pages]                  │ │
│  │                                                   │ │
│  │  Swipe → or Tap Next →                           │ │
│  │                                                   │ │
│  └──────────────────────────────────────────────────┘ │
│                                                        │
│  ┌──────────────────────────────────────────────────┐ │
│  │  [Back]                    [Next] or [Skip]      │ │
│  └──────────────────────────────────────────────────┘ │
└────────────────────────────────────────────────────────┘
```

## Page 4 Detail (Status Indicators)

```
┌────────────────────────────────────────┐
│   Daily Progress Indicators (Page 4)   │
│                                        │
│   Quick actions to mark your day       │
│                                        │
│  ┌──────────────────────────────────┐ │
│  │ ✓  All Done           [Selected] │ │ ← Tappable Card
│  │    Marks ALL activities...        │ │   (Interactive)
│  └──────────────────────────────────┘ │
│                                        │
│  ┌──────────────────────────────────┐ │
│  │ =  Some Done                     │ │ ← Tappable Card
│  │    Indicates SOME activities...  │ │
│  └──────────────────────────────────┘ │
│                                        │
│  ┌──────────────────────────────────┐ │
│  │ ✕  None Done                     │ │ ← Tappable Card
│  │    Marks NO activities...        │ │
│  └──────────────────────────────────┘ │
│                                        │
│  ┌──────────────────────────────────┐ │
│  │ 💡 Pro Tip                        │ │
│  │ The home screen message changes  │ │
│  │ based on your daily status!      │ │
│  └──────────────────────────────────┘ │
└────────────────────────────────────────┘
```

## Tooltip System Flow

```
User opens HomeView for first time
         │
         ↓
   TooltipManager checks UserDefaults
         │
         ├─→ hasSeenAddActivityTooltip = false
         │         │
         │         ↓
         │   Wait 1 second
         │         │
         │         ↓
         │   Show AddActivityTooltip
         │         │
         │         ├─→ User taps X
         │         │         │
         │         │         ↓
         │         │   Save to UserDefaults
         │         │         │
         │         │         ↓
         │         │   Never show again
         │         │
         │         └─→ Auto-dismiss after 10s (optional)
         │
         └─→ hasSeenAddActivityTooltip = true
                   │
                   ↓
            Don't show tooltip
```

## Quick Reference Sheet Structure

```
┌────────────────────────────────┐
│     Quick Reference Sheet       │
│                                │
│  ┌──────────────────────────┐ │
│  │  Daily Status Symbols    │ │
│  │  • ✓ All Done            │ │
│  │  • = Some Done           │ │
│  │  • ✕ None Done           │ │
│  └──────────────────────────┘ │
│                                │
│  ┌──────────────────────────┐ │
│  │  Activity Types          │ │
│  │  • 🔄 Routine            │ │
│  │  • 📅 Reminder           │ │
│  │  • ⭐ Spontaneous        │ │
│  └──────────────────────────┘ │
│                                │
│  ┌──────────────────────────┐ │
│  │  Quick Actions           │ │
│  │  • + Add activity        │ │
│  │  • 📁 Create category    │ │
│  │  • ← Swipe to edit       │ │
│  └──────────────────────────┘ │
│                                │
│  [Watch Full Tutorial]         │
│  [Open Help Guide]             │
└────────────────────────────────┘
```

## Performance Considerations

### Memory Footprint
- ✅ Lightweight views
- ✅ No heavy resources
- ✅ Lazy loading (TabView)
- ✅ No persistent state except UserDefaults

### Startup Impact
- OnboardingWrapperView: Instant (just checks Bool)
- OnboardingFlowView: Only loads if needed
- Minimal UserDefaults reads

### Animation Performance
- Spring animations: 60fps
- TabView page transitions: Native
- No custom drawing or heavy computations

## Testing Strategy

```
┌─────────────────────┐
│ Unit Tests (Future) │
└──────────┬──────────┘
           │
           ├─→ Test TooltipManager state
           ├─→ Test UserDefaults persistence
           └─→ Test navigation logic

┌─────────────────────┐
│   Manual Testing    │
└──────────┬──────────┘
           │
           ├─→ Delete app → Reinstall → See onboarding?
           ├─→ Complete onboarding → Restart → No onboarding?
           ├─→ Re-watch from settings → Works?
           ├─→ Skip onboarding → Goes to app?
           └─→ Tooltips show once → Then disappear?

┌─────────────────────┐
│  Preview Testing    │
└──────────┬──────────┘
           │
           ├─→ Each page individually
           ├─→ Full flow
           ├─→ QuickReferenceSheet
           └─→ Tooltip views
```

## Customization Layers

```
┌────────────────────────────────────┐
│         Visual Layer               │
│  Colors, fonts, spacing            │
│  (Easy to customize)               │
└────────────┬───────────────────────┘
             │
┌────────────┴───────────────────────┐
│         Content Layer              │
│  Text, examples, descriptions      │
│  (String literals - easy to change)│
└────────────┬───────────────────────┘
             │
┌────────────┴───────────────────────┐
│       Structure Layer              │
│  Page order, navigation flow       │
│  (Modular - add/remove pages)      │
└────────────┬───────────────────────┘
             │
┌────────────┴───────────────────────┐
│      Integration Layer             │
│  When to show, how to trigger      │
│  (Flexible - multiple options)     │
└────────────────────────────────────┘
```

## Scalability

### Adding New Pages
```swift
// 1. Change total
private let totalPages = 6  // Was 5

// 2. Add page to TabView
YourNewPage()
    .tag(5)

// 3. Done! Navigation auto-adjusts
```

### Adding New Tooltips
```swift
// 1. Add to TooltipManager
var hasSeenNewTooltip: Bool

// 2. Create tooltip view
struct NewTooltip: View { }

// 3. Add to modifier
case .newFeature: NewTooltip(...)
```

### Localization Ready
```swift
// All text uses String literals
Text("Welcome to EasyStride")

// Easy to convert:
Text(LocalizedStringKey("onboarding.welcome.title"))
```

## Summary

This architecture provides:

1. ✅ **Separation of Concerns** - Each component has one job
2. ✅ **Modularity** - Easy to add/remove features
3. ✅ **Testability** - Clear interfaces, mockable
4. ✅ **Maintainability** - Well documented, logical structure
5. ✅ **Flexibility** - Multiple integration options
6. ✅ **Performance** - Lazy loading, minimal overhead
7. ✅ **User Experience** - Smooth, intuitive, skippable

All designed to teach users about:
- Adding activities ✓
- Creating categories ✓
- Understanding status symbols (✓ = ✕) ✓
