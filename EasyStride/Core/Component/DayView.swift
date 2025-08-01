import SwiftUI
import SwiftData

// MARK: - MonthlyDayView
/// Displays a day inside the month grid with support for:
/// - Status indicator (image background)
/// - Selected-day highlighting
/// - Markers for reminders and routines (with logic tied to their valid ranges)
struct MonthlyDayView: View {
    var day: EasyStride
    @Binding var selectedDay: EasyStride?
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    var activities: [ActivityTaskModel]   // All activities (reminders + routines) available for this week
    var routines: [RoutineDataModel]
    
    @State private var selected: Bool = true
    private let calendar = Calendar.current
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    init(day: EasyStride, selectedDay: Binding<EasyStride?>, routines: [RoutineDataModel], activities: [ActivityTaskModel]) {
        self.day = day
        self._selectedDay = selectedDay
        self.routines = routines
        self.activities = activities
    }

    var body: some View {
        
        dayContent
            .frame(minHeight: 70)
            .onDisappear{
                selected = true
            }
            .onTapGesture {
                withAnimation {
                    if settingVModel.inAppHaptics {
                        triggerVibration(for: .impactOccurred)
                    }
                    selected.toggle()
                    selectedDay = (selectedDay?.id == day.id) ? nil : day
                }
            }
    }
}

// MARK: - Computed Properties & Subviews
extension MonthlyDayView {
    
    /// Main layout for the day cell, includes the background, text, and marker
    private var dayContent: some View {
        VStack() {
            if let dayNum = day.dayOfMonth {
                ZStack(alignment: .bottom) {
                    if selected && hasStatus {
                        // Show background image when status is set
                        ScalableTextView(
                            bold: true,
                            text: "\(dayNum)",
                            baseFontSize: 25,
                            sizeMultiplier: 1.0,
                            maxFontSize: 28
                        )
                        .lineLimit(1)
                        .foregroundStyle(.clear)
                        background
                            .foregroundStyle(day.status?.color ?? .clear)
                            .overlay(
                                Circle()
                                    .stroke(day.isToday ? settingVModel.selectedAccentColor : .clear, lineWidth: 1)
                            )
                        
                    } else {
                        ZStack {
                            background
                                .foregroundStyle(Color.clear)
                            ScalableTextView(
                                bold: true,
                                text: "\(dayNum)",
                                baseFontSize: 25,
                                sizeMultiplier: 1.0,
                                maxFontSize: 28
                            )
                            .lineLimit(1)
                            .foregroundStyle(selectedDay == day || (isSelected) ? settingVModel.selectedAccentColor : textColor)
    //                        .padding(5)
    //                        .background(Color.green)
    //                        .cornerRadius(AppConstants.Sizes.cornerRadius)
                        }
                    }
                }
                // Small capsule below to indicate a reminder or routine on that day
                Circle()
                    .fill(getCapsuleColor)
                    .frame(height: 10, alignment: .bottom)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: 80)
//        .background(.green)
    }

    
    /// Returns a gradient capsule color for both routine and reminder presence
    private var getCapsuleColor: LinearGradient {
        if hasBothEvents {
            return LinearGradient(colors: [AppConstants.Colors.routine, AppConstants.Colors.reminder], startPoint: .leading, endPoint: .trailing)
        } else if hasReminders {
            return LinearGradient(colors: [AppConstants.Colors.reminder, AppConstants.Colors.reminder], startPoint: .leading, endPoint: .trailing)
        } else if hasRoutines {
            return LinearGradient(colors: [AppConstants.Colors.routine, AppConstants.Colors.routine], startPoint: .leading, endPoint: .trailing)
        } else {
            return LinearGradient(colors: [.clear, .clear], startPoint: .leading, endPoint: .trailing)
        }

    }

    /// Returns `true` if the user has selected this specific day
    private var isSelected: Bool {
        selectedDay?.id == day.id
    }

    /// Checks if the day has a status and the view is selected
    private var hasStatus: Bool {
        selected && (day.status != nil && day.status != Status.none)
    }

    /// Dynamic text color depending on the theme, weekend, or today
    private var textColor: Color {
        if isToday {
            return settingVModel.selectedAccentColor
        } else if isDateOder(firstDate: day.date) && day.isWeekend {
            return .red
        } else if isDateOder(firstDate: day.date) {
            return .gray
        } else if day.isWeekend {
            return .red
        }
        return settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black
    }

    /// Returns `true` if this day is today
    private var isToday: Bool {
        day.isToday
    }
    /// True if the day has both reminders and routines
    private var hasBothEvents: Bool {
        !remindersOnDay.isEmpty && hasRoutinesOrActivities()
    }
    /// True if only routines exist for the day
    private var hasRoutines: Bool {
        hasRoutinesOrActivities() || !spontaneous.isEmpty
    }
    /// True if only reminders exist for the day
    private var hasReminders: Bool {
        !remindersOnDay.isEmpty && !hasRoutinesOrActivities()
    }

    /// Filters activities to get only reminders for this day
    private var remindersOnDay: [ActivityTaskModel] {
        activities.filter {
            $0.taskType == .reminder && calendar.isDate($0.startDate, inSameDayAs: day.date)
        }
    }
    /// Filters activities to get only routines
    private var spontaneous: [ActivityTaskModel] {
        activities.filter {
            $0.regular && calendar.isDate($0.startDate, inSameDayAs: day.date)
        }
    }

    /// Filters activities to get only routines
    private var routinesOnDay: [ActivityTaskModel] {
        activities.filter {
            $0.taskType == .routine
        }
    }

    /// Quickly checks if there's at least one matching ActivityTaskModel or RoutineDataModel for the given day.
    /// Returns true if any Activity starts on that day or any Routine repeats on that day within its date range.
    func hasRoutinesOrActivities() -> Bool {
        let calendar = Calendar.current
        let currentDay = calendar.startOfDay(for: day.date)
        let weekday = calendar.component(.weekday, from: currentDay)

        // ✅ Check direct matches in ActivityTaskModel
        for activity in routinesOnDay {
            if calendar.isDate(activity.startDate, inSameDayAs: currentDay) {
                return true
            }

            // Check if linked routine is valid for this day
            if let routine = activity.routine {
                let selectedDays = Set(routine.selectedDays.split(separator: ",").compactMap { Int($0) })
                let start = calendar.startOfDay(for: routine.startDate)
                let end = calendar.startOfDay(for: routine.endDate ?? .distantFuture)

                if selectedDays.contains(weekday) && currentDay >= start && currentDay <= end {
                    return true
                }
            }
        }

        // ✅ Check standalone routines
        for routine in routines {
            let selectedDays = Set(routine.selectedDays.split(separator: ",").compactMap { Int($0) })
            let start = calendar.startOfDay(for: routine.startDate)
            let end = calendar.startOfDay(for: routine.endDate ?? .distantFuture)

            if selectedDays.contains(weekday) && currentDay >= start && currentDay <= end {
                return true
            }
        }

        // ❌ Nothing matched
        return false
    }
    /// Returns the background image for a day's status
    private var background: some View {
        ScalableImageView(imageName: day.status?.getStatusIconName ?? "", baseSize: 50, sizeMultiplier: 1.0, maxSize: 50)
        
    }

}
// MARK: - WeekDayView
/// Displays a single day inside the weekly calendar,
/// showing the day number, optional status icons, and event markers (reminders, routines).
struct WeekDayView: View {
    // MARK: Properties
    var day: EasyStride                  // The specific day this view represents
    @Binding var selectedDay: EasyStride? // The currently selected day in the calendar
    var activities: [ActivityTaskModel]   // All activities (reminders + routines) available for this week
    var routines: [RoutineDataModel]
    var onDayTapped: () -> Void            // Callback triggered when user taps this day
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @State private var selected: Bool = true
    private let calendar = Calendar.current

    // MARK: - Body
    var body: some View {
        Button {
            if settingVModel.inAppHaptics {
                triggerVibration(for: .impactOccurred)
            }
            selected.toggle()
            onDayTapped()
        } label: {
            ZStack {
                VStack {
                    dayOfWeekShort // Top: day of week (Mon, Tue, etc)
                    createDayContent // Main content (date or status icon + bottom event marker)
                }
                .frame(maxWidth: .infinity, maxHeight: 200)
            }
        }
        .buttonStyle(.plain)
        .onDisappear{
            selected = true
        }
    }
}

// MARK: - Components
extension WeekDayView {
    /// Displays the abbreviated day of the week ("Mon", "Tue", etc.)
    private var dayOfWeekShort: some View {
        ScalableTextView(
            bold: true,
            text: day.dayOfWeekShort,
            baseFontSize: 20,
            sizeMultiplier: 1.0,
            maxFontSize: 21
        )
        .foregroundStyle(selectedDay == day || (day.isToday && selectedDay == nil) ? settingVModel.selectedAccentColor : textColor)
    }

    /// Creates the main display: either the day number, or the special status icon.
    @ViewBuilder
    private var createDayContent: some View {
        VStack {
            if selected && (day.status != nil && day.status != Status.none) {
                // Show special status icon if selected and has a custom status
                background
                    .foregroundStyle(day.status?.color ?? .clear)
            } else {
                ZStack {
                    background
                        .foregroundStyle(.clear)
                    // Otherwise, show the day number (1,2,3..)
                    ScalableTextView(
                        bold: true,
                        text: "\(day.dayOfMonth ?? 0)",
                        baseFontSize: 25,
                        sizeMultiplier: 1.0,
                        maxFontSize: 28
                    )
                    .foregroundStyle(selectedDay == day || (day.isToday && selectedDay == nil) ? settingVModel.selectedAccentColor : textColor)
                    .frame(maxWidth: .infinity, minHeight: 120)
                }
            }

            // Bottom Event Markers (routine + reminder)
            if hasBothEvents {
                Capsule()
                    .fill(LinearGradient(colors: [AppConstants.Colors.routine, AppConstants.Colors.reminder], startPoint: .leading, endPoint: .trailing))
                    .frame(width: 50, height: 10)
            } else if hasReminders {
                Capsule().fill(.purple).frame(width: 50, height: 10)
            } else if hasRoutines {
                Capsule().fill(.green).frame(width: 50, height: 10)
            } else {
                Capsule().fill(.clear).frame(width: 50, height: 10)
            }
        }
    }

    /// Checks if a given date is older than today
    private func isDateOlderThanToday(_ date: Date) -> Bool {
        let today = calendar.startOfDay(for: Date())
        return calendar.startOfDay(for: date) < today
    }
    /// Dynamic text color depending on the theme, weekend, or today
    private var textColor: Color {
        if isToday {
            return .red
        } else if isDateOder(firstDate: day.date) && day.isWeekend {
            return .red
        } else if isDateOder(firstDate: day.date) {
            return .gray
        } else if day.isWeekend {
            return .red
        }
        return settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black
    }
    /// Returns `true` if this day is today
    private var isToday: Bool {
        day.isToday
    }
}

// MARK: - Event Detection Logic
extension WeekDayView {
    /// True if the day has both reminders and routines
    private var hasBothEvents: Bool {
        !remindersOnDay.isEmpty && hasRoutinesOrActivities()
    }

    /// True if only reminders exist for the day
    private var hasReminders: Bool {
        !remindersOnDay.isEmpty && !hasRoutinesOrActivities()
    }

    /// True if only routines exist for the day
    private var hasRoutines: Bool {
        hasRoutinesOrActivities() || !spontaneous.isEmpty
    }
    /// ✅ Fix: Ensure a valid icon is always returned
      private var background: some View {
          return ScalableImageView(imageName: day.status?.getStatusIconName ?? "", baseSize: 120, sizeMultiplier: 1.0, maxSize: 120)
      }

    /// Filters activities to get only reminders for this day
    private var remindersOnDay: [ActivityTaskModel] {
        activities.filter {
            $0.taskType == .reminder && calendar.isDate($0.startDate, inSameDayAs: day.date)
        }
    }

    /// Filters activities to get only routines
    private var routinesOnDay: [ActivityTaskModel] {
        activities.filter {
            $0.taskType == .routine
        }
    }
    /// Filters activities to get only routines
    private var spontaneous: [ActivityTaskModel] {
        activities.filter {
            $0.regular && calendar.isDate($0.startDate, inSameDayAs: day.date)
        }
    }

    /// Quickly checks if there's at least one matching ActivityTaskModel or RoutineDataModel for the given day.
    /// Returns true if any Activity starts on that day or any Routine repeats on that day within its date range.
    func hasRoutinesOrActivities() -> Bool {
        let calendar = Calendar.current
        let currentDay = calendar.startOfDay(for: day.date)
        let weekday = calendar.component(.weekday, from: currentDay)

        // ✅ Check direct matches in ActivityTaskModel
        for activity in routinesOnDay {
            if calendar.isDate(activity.startDate, inSameDayAs: currentDay) {
                return true
            }

            // Check if linked routine is valid for this day
            if let routine = activity.routine {
                let selectedDays = Set(routine.selectedDays.split(separator: ",").compactMap { Int($0) })
                let start = calendar.startOfDay(for: routine.startDate)
                let end = calendar.startOfDay(for: routine.endDate ?? .distantFuture)

                if selectedDays.contains(weekday) && currentDay >= start && currentDay <= end {
                    return true
                }
            }
        }

        // ✅ Check standalone routines
        for routine in routines {
            let selectedDays = Set(routine.selectedDays.split(separator: ",").compactMap { Int($0) })
            let start = calendar.startOfDay(for: routine.startDate)
            let end = calendar.startOfDay(for: routine.endDate ?? .distantFuture)

            if selectedDays.contains(weekday) && currentDay >= start && currentDay <= end {
                return true
            }
        }

        // ❌ Nothing matched
        return false
    }

}

// MARK: - Date Extension
extension Date {
    /// Quickly check if two dates are on the same day
    func isSameDay(as otherDate: Date) -> Bool {
        Calendar.current.isDate(self, inSameDayAs: otherDate)
    }
}
