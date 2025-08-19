//
//  CategoryReminderView.swift
//  EasyStride
//
//  Created by Zlanny on 4/21/25.
//

import SwiftUI
import SwiftData

struct CategoryReminderView: View {
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true
    @State var settingVModel: SettingViewModel
    let reminder: ActivityTaskModel
    let activities: [ActivityTaskModel]
    let modelController: ModelContext
    var showChecked: Bool = true
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    @State var mainVModel: MainViewModel
    @State private var isExpanded: Bool = false
    @State private var alert: AppAlert?
    
    var body: some View {
        VStack(alignment: .leading) {
            // MARK: Main Cell Layout
            VStack   {
                HStack(alignment: .top, spacing: AppConstants.Spacing.small) {
                    StatusIndicatorView(color: AppConstants.Colors.reminder)
                        // Reminder title + notes + time
                    CategoryReminderDetailsView(title: reminder.activityText, note: reminder.notes,endingTime: reminder.startDate, startTime: reminder.startTime, color: noteMainItemColor())
                   if showChecked {
                       CheckBoxIconView(iconName: reminder.isComplete)
                           .frame(maxHeight: .infinity)
                           .onTapGesture {
                               if isSameDate(firstDate: reminder.startDate) {
                                   toggleCompletion()
                               } else {
                                   alert = AppAlert(title: "Invalid Date", message: "Cant complete task on a date that has passed or is in the future", cancelText: "Got it")
                               }
                           }
                    }
                }
                // Category pills
                if let category = reminder.category, !category.isEmpty {
                    CateroyListView(categoryList: category)
                }
                
            }.activityBackgroundWithOverlay(
                resolvedColor: clearBackground(),
                strokeColor: resolvedColor,
                opacity: backgroundOpacity()
            )
            // Expanded Content
            if let notes = reminder.notes, !notes.isEmpty, isExpanded {
                SubTextView(title: notes, color: noteColor())
                    .padding()
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
            
        }
        .reusableAlert($alert)
        .background(fullBackgroundOpacity())
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        .listRowInsets(.init(top: AppConstants.Spacing.small, leading: 16, bottom: 0, trailing: 16))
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
extension CategoryReminderView {
    private var resolvedColor: Color {
        Color(hex: reminder.colorHex) ?? .gray
    }
    private func toggleCompletion() {
        withAnimation {
            if settingVModel.inAppHaptics {
                triggerVibration(for: .impactOccurred)
            }
            reminder.isComplete = (reminder.isComplete == .complete) ? .pending : .complete
            reminder.isCompleteString = reminder.isComplete == .complete ? true : false
            if reminder.isCompleteString == true {
                reminder.complationTime = Date()
                UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [reminder.id.uuidString])
                UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [reminder.id.uuidString])
            } else {
                reminder.complationTime = nil
                if notificationsEnabled {
                    scheduleNotification(for: reminder, titlle: reminder.taskType ?? .routine)
                }
            }
            attemptSaveContext(context: modelController) {  generatedAlert in
                alert = generatedAlert
            }
            updateOrCreateCurrentDay()

        }
    }
    private func updateOrCreateCurrentDay() {
        guard let _ = mainVModel.dayStatus else {
            createNewCurrentDay(with: reminder.isComplete)
            return
        }
        mainVModel.dayStatus?.status = evaluateCompletionStatus(for: activities)
        attemptSaveContext(context: modelController) {  generatedAlert in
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
        modelController.insert(newDay)
        attemptSaveContext(context: modelController) {  generatedAlert in
            alert = generatedAlert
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

}
//#Preview {
//    CategoryReminderView()
//}
