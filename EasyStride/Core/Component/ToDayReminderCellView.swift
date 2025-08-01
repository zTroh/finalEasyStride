//
//  ToDayReminderCellView.swift
//  EasyStride
//
//  Created by Zlanny on 1/29/25.
//
import SwiftUI
import SwiftData

/// A view representing a single reminder task for today's date.
/// This includes task title, notes, completion checkbox, and category tags.
struct ToDayReminderCellView: View {
    // MARK: - Environment & Dependencies
    @State var settingVModel: SettingViewModel
    let activity: ActivityTaskModel
    let activities: [ActivityTaskModel]
    let currentDay: EasyStride?
    
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(\.modelContext) private var modelContext: ModelContext
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    @Environment(\.presentationMode) var presentationMode
    // MARK: - View States
    @State private var isExpanded: Bool = false
    @State private var alert: AppAlert?
    
    // MARK: - View Body
    var body: some View {
        VStack(alignment: .leading) {
            // MARK: Main Cell Layout
            VStack {
                HStack(alignment: .top, spacing: AppConstants.Spacing.small) {
                    StatusIndicatorView(color: AppConstants.Colors.reminder)
                    
                    // Reminder title + notes + time
                    ReminderDetailsView(
                        title: activity.activityText,
                        note: activity.notes,
                        status: activity.isComplete,
                        date: activity.startDate,
                        time: activity.startTime,
                        color: noteMainItemColor(),
                        lineLimit: true
                    )
                    
                    // Completion checkbox
                    CheckBoxIconView(iconName: activity.isComplete)
                        .frame(maxHeight: .infinity)
                        .onTapGesture {
                            if userDefaultsDateIsToday() {
                                toggleCompletion()
                            } else {
                                presentationMode.wrappedValue.dismiss()
                            }
                            
                        }
                }

                // Category pills
                if let category = activity.category, !category.isEmpty {
                    CateroyListView(categoryList: category)
                }
            }
            .activityBackgroundWithOverlay(
                resolvedColor: clearBackground(),
                strokeColor: resolvedColor,
                opacity: backgroundOpacity()
            )
            
            // MARK: Expandable Notes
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

    private var resolvedColor: Color {
        Color(hex: activity.colorHex) ?? .gray
    }

    // MARK: - Completion Logic
    private func toggleCompletion() {
        withAnimation {
            if settingVModel.inAppHaptics {
                triggerVibration(for: .impactOccurred)
            }
            
            
            // Toggle the completion status manually
            if activity.isComplete == .complete {
                activity.isComplete = .pending
                activity.isCompleteString = false
                activity.complationTime = nil
               if notificationsEnabled {
                   scheduleNotification(for: activity, titlle: activity.taskType ?? .routine)
                }
            } else {
                activity.isComplete = .complete
                activity.isCompleteString = true
                activity.complationTime = Date()
                UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [activity.id.uuidString])
                UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [activity.id.uuidString])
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
