//
//  ActivityCellView.swift
//  EasyStride
//
//  Created by Zlanny on 1/3/25.
//

import SwiftUI
import SwiftData

/// A reusable view that represents a completed activity (reminder or routine) for today.
/// Provides details like title, time, notes, category, and allows unchecking (marking as pending).
struct ToDayComplatedActivityCellView: View {
    // MARK: - Environment & State
    @State var settingVModel: SettingViewModel
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    let activity: ActivityTaskModel
    let activities: [ActivityTaskModel]
    var modelContext: ModelContext
    @Binding var presentationMode: PresentationMode
    @State private var isExpanded: Bool = false
    @State private var checkBoxSize: CGSize = .zero
    @State private var alert: AppAlert?
    // MARK: - View Body
    var body: some View {
        VStack(alignment: .leading) {
            VStack(alignment: .leading) {
                HStack(alignment: .top) {
                    // Left status indicator (only for reminders/routines)
                    if activity.taskType != .today {
                        StatusIndicatorView(color: indicatorColor)
                    }

                    // Main details column
                    VStack(alignment: .leading) {
                        VStack(alignment: .leading, spacing: 0) {
                            MainTextView(title: activity.activityText, color: textColor())
                            if let notes = activity.notes, !notes.isEmpty {
                                SmallImageView(iconName: AppConstants.IconNames.textAppend, color: textColor())
                            }
                        }
                        .padding(.bottom, AppConstants.Spacing.small)

                        // Subtext: Dates and Days
                        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
                            if activity.taskType == .reminder {
                                SubTextView(
                                    title: "Ending: Today - \(getMonthAndYear(from: activity.startDate))",
                                    color: textColor()
                                )
                            }

                            if activity.taskType == .routine, let daysOfWeek = activity.daysOfWeek {
                                SubTextView(
                                    title: sortedAndFormattedSelectedDays(daysOfWeek),
                                    color: textColor()
                                )
                            }

                            if let endDate = activity.endDate {
                                SubTextView(
                                    title: "Ending: \(dayOfWeek(from: activity.startDate)) - \(getMonthAndYear(from: endDate))",
                                    color: textColor()
                                )
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    // Right completion checkbox
                    if activity.taskType != .today {
                        CheckBoxIconView(iconName: .complete)
                            .frame(maxHeight: .infinity)
                            .onTapGesture {
                                if userDefaultsDateIsToday(){
                                    toggleCompletion()
                                } else {
                                    $presentationMode.wrappedValue.dismiss()
                                }
                            }
                    }
                }

                // Category list if available
                if let category = activity.category, !category.isEmpty {
                    CateroyListView(categoryList: category)
                }
            }
            .activityBackgroundWithOverlay(
                resolvedColor: clearOverlayBackground(),
                strokeColor: resolvedColor,
                opacity: backgroundOpacity()
            )

            // Expanded notes
            if let notes = activity.notes, !notes.isEmpty, isExpanded {
                SubTextView(title: notes, color: textColor())
                    .padding()
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .background(containerBackgroundColor())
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

    // MARK: - Actions

    /// Toggles activity completion back to pending and updates status model.
    private func toggleCompletion() {
        withAnimation {
            if settingVModel.inAppHaptics {
                triggerVibration(for: .impactOccurred)
            }
            
            activity.isComplete = .pending
            activity.isCompleteString = false
            activity.complationTime = nil

            if mainVModel.dayStatus == nil {
                createNewCurrentDay()
            } else {
                mainVModel.dayStatus?.status = updatedDayStatus()
            }
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [activity.id.uuidString])
            UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [activity.id.uuidString])
            
            
            attemptSaveContext(context: modelContext) {  generatedAlert in
                alert = generatedAlert
            }
            updateOrCreateCurrentDay()
        }
    }
    private func updateOrCreateCurrentDay() {
        guard let _ = mainVModel.dayStatus else {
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

    /// Creates a new `EasyStride` entry for the current day.
    private func createNewCurrentDay() {
        let now = Date()
        let newDay = EasyStride(
            date: now,
            dayOfMonth: Calendar.current.component(.day, from: now),
            status: updatedDayStatus(),
            dateMarked: now
        )
        mainVModel.dayStatus = newDay
        modelContext.insert(newDay)
    }

    /// Returns the correct status for the current day based on activity completion.
    private func updatedDayStatus() -> Status {
        mainVModel.decrementComplatedActivity()
        return mainVModel.isActivitiesCompleted()
            ? .checked
            : mainVModel.complatedActivity == 0 ? .none : .neutral
    }

    // MARK: - UI Helpers

    /// Returns the resolved main activity color.
    private var resolvedColor: Color {
        Color(hex: activity.colorHex) ?? .gray
    }
   
    /// Chooses the correct background container color.
    private func containerBackgroundColor() -> Color {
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


    /// Calculates background overlay opacity (0.0–1.0 range).
    private func backgroundOpacity() -> Double {
        let isSystem = settingVModel.selectedBackgroundColor == .system
        let isDark = isSystem ? colorScheme == .dark : settingVModel.backgroundColor() == .dark

        return isDark ? AppConstants.OpacityTests.background : 9
    }

    /// Background overlay fallback color.
    /// Returns `.clear` in dark mode, otherwise uses resolvedColor.
    private func clearOverlayBackground() -> Color {
        let isSystem = settingVModel.selectedBackgroundColor == .system
        let isDark = isSystem ? colorScheme == .dark : settingVModel.backgroundColor() == .dark
        
        return isDark ? .clear : resolvedColor
    }

    /// Color for subtext and labels.
    /// Returns white in dark mode, otherwise derives a suitable text color from `resolvedColor`.
    private func textColor() -> Color {
        let isSystem = settingVModel.selectedBackgroundColor == .system
        let isDark = isSystem ? colorScheme == .dark : settingVModel.backgroundColor() == .dark

        return isDark ? .white : getTextColor(for: resolvedColor)
    }


    /// Returns status color based on task type.
    private var indicatorColor: Color {
        switch activity.taskType {
        case .reminder: return AppConstants.Colors.reminder
        case .routine: return AppConstants.Colors.routine
        default: return .clear
        }
    }
}
