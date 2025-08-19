//
//  CalendarComplatedActivityCellView.swift
//  EasyStride
//
//  Created by Zlanny on 4/15/25.
//

import SwiftUI

struct CalendarComplatedActivityCellView: View {
    @State var settingVModel: SettingViewModel
    let colorScheme: ColorScheme
    let activity: ActivityTaskModel
    var calendarNagivationPage: CalendarNavigationPage
    @State private var isExpanded: Bool = false
    var body: some View {
        if #available(iOS 20.6, *) {
            VStack(alignment: .leading){
            VStack {
             HStack(spacing: AppConstants.Spacing.small) {
                 CalendarActivityDetailView(title:activity.activityText, note: activity.notes, status: activity.isComplete, time: activity.isComplete == .complete ? activity.complationTime : activity.startTime, dayWeek: activity.startTime, color: noteMainItemColor2026())
                 CheckBoxIconView(iconName: .complete)
                }
                if let category = activity.category, category.count > 0  {
                    CateroyListView(categoryList: category)
                }
            }
                // Expanded Content
                if let notes = activity.notes, !notes.isEmpty, isExpanded {
                    Divider()
                    SubTextView(title: notes, color: noteMainItemColor2026())
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
        }
            .modifier(
                CalendarGlassEffectModify(
                    color: fullForIos20206(),
                    isGlass: calendarNagivationPage == .week
                ? true : false)
            )
            .onTapGesture {
                withAnimation {
                    if settingVModel.inAppHaptics {
                        triggerVibration(for: .impactOccurred)
                    }
                    isExpanded.toggle()
                }
            }
            
        } else {
            VStack(alignment: .leading){
            VStack {
             HStack(spacing: AppConstants.Spacing.small) {
                 CalendarActivityDetailView(title:activity.activityText, note: activity.notes, status: activity.isComplete, time: activity.isComplete == .complete ? activity.complationTime : activity.startTime, dayWeek: activity.startTime, color: noteMainItemColor())
                 CheckBoxIconView(iconName: .complete)
                }
                if let category = activity.category, category.count > 0  {
                    CateroyListView(categoryList: category)
                }
            }
            .activityBackgroundWithOverlay(resolvedColor: clearBackground(), strokeColor: resolvedColor, opacity: backgroundOpacity())
                // Expanded Content
                if let notes = activity.notes, !notes.isEmpty, isExpanded {
                    SubTextView(title: notes, color: noteColor())
                        .padding()
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
        }
            .background(fullBackgroundOpacity())
            .cornerRadius(AppConstants.Sizes.cornerRadius)
            .onTapGesture {
                withAnimation {
                    if settingVModel.inAppHaptics {
                        triggerVibration(for: .impactOccurred)
                    }
                    isExpanded.toggle()
                }
            }
            
        }
    }

    private var resolvedColor: Color {
        Color(hex: activity.colorHex) ?? .gray
    }
    // MARK: - Background Logic
    private func fullBackgroundOpacity() -> Color {
        let isSystem = settingVModel.selectedBackgroundColor == .system
        let isDarkMode = colorScheme == .dark
        let isCustomDark = settingVModel.backgroundColor() == .dark

        // Case 1: System dark or custom dark → use resolved color with opacity
        if (isSystem && isDarkMode) || (!isSystem && isCustomDark) {
            return resolvedColor.opacity(AppConstants.OpacityTests.background)
        }

        // Case 2: System light or custom light → use notepad color
        return Color(AppConstants.Colors.notePadColor)
    }
    private func fullForIos20206() -> Color {
        let isSystem = settingVModel.selectedBackgroundColor == .system
        let isDarkMode = colorScheme == .dark
        let isCustomDark = settingVModel.backgroundColor() == .dark
        // Case 2: System light or custom light → use notepad color
        return resolvedColor
    }

    private func backgroundOpacity() -> Double {
        let isSystem = settingVModel.selectedBackgroundColor == .system
        let isDark = isSystem ? colorScheme == .dark : settingVModel.backgroundColor() == .dark

        return isDark ? AppConstants.OpacityTests.background : 9
    }

    private func clearBackground() -> Color {
        let isSystem = settingVModel.selectedBackgroundColor == .system
        let isDark = isSystem ? colorScheme == .dark : settingVModel.backgroundColor() == .dark
        
        return isDark ? .clear : resolvedColor
    }

    private func noteColor() -> Color {
        let isSystem = settingVModel.selectedBackgroundColor == .system
        let isDark = isSystem ? colorScheme == .dark : settingVModel.backgroundColor() == .dark

        return isDark ? .white :.black
    }

    private func noteMainItemColor() -> Color {
        let isSystem = settingVModel.selectedBackgroundColor == .system
        let isDark = isSystem ? colorScheme == .dark : settingVModel.backgroundColor() == .dark

        return isDark ? .white : getTextColor(for: resolvedColor)
    }
    private func noteMainItemColor2026() -> Color {
        let isSystem = settingVModel.selectedBackgroundColor == .system
        let isDark = isSystem ? colorScheme == .dark : settingVModel.backgroundColor() == .dark

        return calendarNagivationPage == .week ? isDark ? .white : .black : getTextColor(for: resolvedColor)
    }

}

//#Preview {
//    CalendarComplatedActivityCellView()
//}
