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
    @State private var isExpanded: Bool = true
    var body: some View {
        if #available(iOS 20.6, *) {
            VStack(alignment: .leading){
                VStack {
                    HStack(spacing: AppConstants.Spacing.small) {
                        StatusIndicatorView(
                            color: indicatorColor(
                                activityType: activity.taskType ?? .today
                            )
                        )
                        CalendarActivityDetailView(title:activity.activityText, note: activity.notes, status: activity.isComplete, time: activity.isComplete == .complete ? activity.complationTime : activity.startTime, dayWeek: activity.startTime, color: noteColor())
                        CheckBoxIconView(iconName: .complete)
                    }
                    if let category = activity.category, category.count > 0  {
                        CateroyListView(categoryList: category)
                    }
                }
                // Expanded Content
                if let notes = activity.notes, !notes.isEmpty, isExpanded {
                    Divider()
                    SubTextView(title: notes, color: noteColor())
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .modifier(
                CalendarGlassEffectModify(
                    color: glassTintColor(),
                    isGlass: calendarNagivationPage == .week)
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
                        StatusIndicatorView(
                            color: indicatorColor(
                                activityType: activity.taskType ?? .today
                            )
                        )
                        CalendarActivityDetailView(title:activity.activityText, note: activity.notes, status: activity.isComplete, time: activity.isComplete == .complete ? activity.complationTime : activity.startTime, dayWeek: activity.startTime, color: noteColor())
                        CheckBoxIconView(iconName: .complete)
                    }
                    if let category = activity.category, category.count > 0  {
                        CateroyListView(categoryList: category)
                    }
                }
                // Expanded Content
                if let notes = activity.notes, !notes.isEmpty, isExpanded {
                    Divider()
                    SubTextView(title: notes, color: noteColor())
                }
            }
            .activityBackgroundWithOverlay(
                resolvedColor: resolvedColor(for: activity.colorHex),
                strokeColor: resolvedColor(for: activity.colorHex),
                opacity: backgroundOpacity()
            )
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
    
    private func backgroundOpacity() -> Double {
        let isSystem = settingVModel.selectedBackgroundColor == .system
        let isDark = isSystem ? colorScheme == .dark : settingVModel.backgroundColor() == .dark
        
        if isDark {
            if calendarNagivationPage == .week {
                return AppConstants.OpacityTests.background
            } else {
                return 9
            }
        } else {
            return 9
        }
    }
    
    private func noteColor() -> Color {
        let isSystem = settingVModel.selectedBackgroundColor == .system
        let isDark = isSystem ? colorScheme == .dark : settingVModel.backgroundColor() == .dark
        
        if isDark {
            return calendarNagivationPage == .week ? .white : getTextColor(for: resolvedColor(for: activity.colorHex))
        } else {
            return getTextColor(for: resolvedColor(for: activity.colorHex))
        }
    }
    
    private func glassTintColor() -> Color {
        let isSystem = settingVModel.selectedBackgroundColor == .system
        let isDark = isSystem ? colorScheme == .dark : settingVModel.backgroundColor() == .dark
        

        if isDark {
            return calendarNagivationPage == .week ? .clear : resolvedColor(for: activity.colorHex)
        } else {
            return resolvedColor(for: activity.colorHex)
        }
        
    }
    
}

//#Preview {
//    CalendarComplatedActivityCellView()
//}

