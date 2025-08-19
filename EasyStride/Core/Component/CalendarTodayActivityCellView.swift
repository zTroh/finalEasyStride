//
//  CalendarTodayActivityItemView.swift
//  EasyStride
//
//  Created by Zlanny on 4/13/25.
//

import SwiftUI
import SwiftData

struct CalendarTodayActivityCellView: View {
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true
    let activity: ActivityTaskModel
    let activities: [ActivityTaskModel]
    let currentDay: EasyStride?
    let colorScheme: ColorScheme
    var calendarNagivationPage: CalendarNavigationPage
    @State var mainVModel: MainViewModel
    @State var settingVModel: SettingViewModel
    @Environment(\.modelContext) private  var modelContext: ModelContext
    @State private var isExpanded: Bool = false
    @State private var alert: AppAlert?
    var body: some View {
        if #available(iOS 20.6, *) {
            VStack(alignment: .leading){
            VStack {
                HStack(spacing: AppConstants.Spacing.small) {
                        StatusIndicatorView(color: activity.taskType == .reminder ? AppConstants.Colors.reminder : AppConstants.Colors.routine)
                    
                    CalendarActivityDetailView(title:activity.activityText, note: activity.notes, status: activity.isComplete, time: activity.isComplete == .complete ? activity.complationTime : activity.startTime, dayWeek: activity.startTime,color: noteMainItemColor2026())
                        CheckBoxIconView(iconName: activity.isComplete)
                            .onTapGesture {
                                    if isSameDate(firstDate: activity.startDate) {
                                        toggleCompletion()
                                }
                            }
                    
                }
                if let category = activity.category, category.count > 0  {
                    CateroyListView(categoryList: category)
                }
            }
                // Expanded Content
                if let notes = activity.notes, !notes.isEmpty, isExpanded {
                    SubTextView(title: notes, color: noteMainItemColor2026())
                        Divider()
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
        }.modifier(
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
                        StatusIndicatorView(color: activity.taskType == .reminder ? AppConstants.Colors.reminder : AppConstants.Colors.routine)
                    
                    CalendarActivityDetailView(title:activity.activityText, note: activity.notes, status: activity.isComplete, time: activity.isComplete == .complete ? activity.complationTime : activity.startTime, dayWeek: activity.startTime,color: noteMainItemColor())
                        CheckBoxIconView(iconName: activity.isComplete)
                            .onTapGesture {
                                    if isSameDate(firstDate: activity.startDate) {
                                        toggleCompletion()
                                }
                            }
                    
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
    // MARK: - Helper: Set opacity based on selected navigation page
       private func backgroundOpacity(for page: CalendarNavigationPage) -> Double {
           switch page {
           case .week: return settingVModel.backgroundColor() == .dark ?  AppConstants.OpacityTests.background  : 9
           case .month: return 9    // Softer in month view
           }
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
    private func noteMainItemColor2026() -> Color {
        let isSystem = settingVModel.selectedBackgroundColor == .system
        let isDark = isSystem ? colorScheme == .dark : settingVModel.backgroundColor() == .dark

        return calendarNagivationPage == .week ? isDark ? .white : .black : getTextColor(for: resolvedColor)
    }


    private func noteMainItemColor() -> Color {
        let isSystem = settingVModel.selectedBackgroundColor == .system
        let isDark = isSystem ? colorScheme == .dark : settingVModel.backgroundColor() == .dark

        return isDark ? .white : getTextColor(for: resolvedColor)
    }

    private var resolvedColor: Color {
        Color(hex: activity.colorHex) ?? .gray
    }

    private func toggleCompletion() {
        withAnimation {
            if settingVModel.inAppHaptics {
                triggerVibration(for: .impactOccurred)
            }
            
            activity.isComplete = (activity.isComplete == .complete) ? .pending : .complete
            activity.isCompleteString = activity.isComplete == .complete ? true : false
            if activity.isComplete == .complete {
                activity.complationTime = Date()
                UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [activity.id.uuidString])
                UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [activity.id.uuidString])
            } else {
                activity.complationTime = nil
                if notificationsEnabled {
                    scheduleNotification(for: activity, titlle: activity.taskType ?? .routine)
                }
            }
           
            attemptSaveContext(context: modelContext) {  generatedAlert in
                alert = generatedAlert
            }
            updateOrCreateCurrentDay()
        }
    }

    private func updateOrCreateCurrentDay() {
        guard let _ = currentDay else {
            createNewCurrentDay(with: activity.isComplete)
            
            return
        }
        mainVModel.dayStatus?.status = evaluateCompletionStatus(for: activities)
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }

    /// Creates a new `EasyStride` instance for the current day with the given repeated activity.
    /// - Parameter repeated: The `RoutineDataModel` representing the repeated activity.
    private func createNewCurrentDay(with status: CompletionStatus) {
        // Get the current date
        let currentDate = Date()
        
        // Create a new `EasyStride` instance
        let newDay = EasyStride(
            date: currentDate,
            dayOfMonth: Calendar.current.component(.day, from: currentDate),
            status: evaluateCompletionStatus(for: activities),
            dateMarked: currentDate
        )
        // Insert the new `EasyStride` into the model context
        mainVModel.dayStatus = newDay
        modelContext.insert(newDay)
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }
    
}

//#Preview {
//    CalendarTodayActivityItemView()
//}
