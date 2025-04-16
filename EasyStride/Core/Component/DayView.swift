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

    @Environment(\.modelContext) private var modelContext
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Query private var activities: [ActivityTaskModel]
    @Query private var routines: [ActivityTaskModel]
    
    @State private var selected: Bool = true
    private let calendar = Calendar.current

    init(day: EasyStride, selectedDay: Binding<EasyStride?>) {
        self.day = day
        self._selectedDay = selectedDay
        self._activities = Query(filter: ActivityTaskModel.returnReminders(date: day.date))
        self._routines = Query(filter: ActivityTaskModel.returnRoutines(date: day.date))
    }

    var body: some View {
        Button {
            withAnimation {
                triggerVibration(for: .impactOccurred)
                selected.toggle()
                selectedDay = (selectedDay?.id == day.id) ? nil : day
            }
        } label: {
            dayContent
        }
    }
}

// MARK: - Computed Properties & Subviews
extension MonthlyDayView {
    
    /// Main layout for the day cell, includes the background, text, and marker
    private var dayContent: some View {
        VStack {
            if let dayNum = day.dayOfMonth {
                ZStack {
                    if selected && hasStatus {
                        // Show background image when status is set
                        background
                            .foregroundStyle(day.status?.color ?? .clear)
                    } else {
                        // Regular text display with accent circle on selected
                        Circle()
                            .fill(settingVModel.selectedAccentColor.opacity(isSelected ? 0.3 : 0))
                        ScalableTextView(
                            bold: isToday,
                            text: "\(dayNum)",
                            baseFontSize: 20,
                            sizeMultiplier: 1.0,
                            maxFontSize: 25
                        )
                        .lineLimit(1)
                        .foregroundStyle(textColor)
                    }
                }
                // Small capsule below to indicate a reminder or routine on that day
                Circle()
                    .fill(getCapsuleColor)
                    .frame(height: 10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: 60)
    }

    /// Returns a gradient capsule color for both routine and reminder presence
    private var getCapsuleColor: LinearGradient {
        switch (hasRecurringReminders, hasRoutines) {
        case (true, true):
            return LinearGradient(colors: [AppConstants.Colors.routine, AppConstants.Colors.reminder], startPoint: .leading, endPoint: .trailing)
        case (true, false):
            return LinearGradient(colors: [AppConstants.Colors.reminder, AppConstants.Colors.reminder], startPoint: .leading, endPoint: .trailing)
        case (false, true):
            return LinearGradient(colors: [AppConstants.Colors.routine, AppConstants.Colors.routine], startPoint: .leading, endPoint: .trailing)
        default:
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
            return .red
        } else if isDateOlderThanToday && day.isWeekend {
            return .red
        } else if isDateOlderThanToday {
            return .gray
        } else if day.isWeekend {
            return .red
        }
        return settingVModel.backgroundColor() == .dark ? .white : .black
    }

    /// Returns `true` if this day is today
    private var isToday: Bool {
        day.isToday
    }

    /// Determines if any reminder should be shown on this day
    private var hasRecurringReminders: Bool {
        activities.contains { reminder in
            guard let reminder = reminder.reminder else { return false }
            return shouldDisplayReminder(reminder, for: day.date)
        }
    }

    /// ✅ Determines if a routine marker should appear for this day (past, present, or future).
    /// A marker is shown if:
    /// 1. The weekday matches the routine's selected days.
    /// 2. The day falls within the routine's start and end dates (inclusive).
    /// ✅ This allows the marker to be shown for both active and completed routines.
    private var hasRoutines: Bool {
        routines.contains { activity in
            // Unwrap the associated routine model
            guard let routine = activity.routine else { return false }

            // Extract values
            let selectedDays = routine.selectedDays               // e.g., "1,7" for Sunday and Saturday
            let startDate = calendar.startOfDay(for: routine.startDate)
            let endDate = calendar.startOfDay(for: routine.endDate ?? Date()) // Defaults to today if missing

            // The day being rendered
            let currentDay = calendar.startOfDay(for: day.date)
            let currentWeekday = String(calendar.component(.weekday, from: currentDay)) // Get weekday as string

            // Check if this date is in the selectedDays string (e.g., "1,3,7" contains "7")
            let isMatchingWeekday = selectedDays.contains(currentWeekday)

            // Check if the current day is within the range of the routine's duration
            let isWithinRange = currentDay >= startDate && currentDay <= endDate

            // ✅ Only show marker if both conditions are met
            return isMatchingWeekday && isWithinRange
        }
    }
    /// Returns the background image for a day's status
    private var background: some View {
        ScalableImageView(imageName: day.status?.getStatusIconName ?? "", baseSize: 40, sizeMultiplier: 1.0, maxSize: 40)
    }

    /// Returns `true` if this date is earlier than today
    private var isDateOlderThanToday: Bool {
        let today = calendar.startOfDay(for: Date())
        let inputDate = calendar.startOfDay(for: day.date)
        return inputDate < today
    }
}





// MARK: - WeekDayView
struct WeekDayView: View {
    var day: EasyStride
    @Binding var selectedDay: EasyStride?
    private let calendar = Calendar.current
    var onDayTapped: () -> Void
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Query private var activities: [ActivityTaskModel]
    @Query private var routines: [ActivityTaskModel]
    @State private var selected: Bool  = true
    init(day: EasyStride, selectedDay: Binding<EasyStride?>, onDayTapped: @escaping () -> Void) {
        self.day = day
        self._selectedDay = selectedDay
        self.onDayTapped = onDayTapped
        self._activities = Query(filter: ActivityTaskModel.returnReminders(date: day.date))
        self._routines = Query(filter: ActivityTaskModel.returnRoutines(date: day.date))
    }

    var body: some View {
        Button {
            selected = !selected
            onDayTapped()
        } label: {
            ZStack {
                if selectedDay == day {
                    RoundedRectangle(cornerRadius: AppConstants.Sizes.cornerRadius)
                        .foregroundColor(settingVModel.selectedAccentColor.opacity(0.3))
                }
                VStack {
                    dayOfWeekShort
                    createDayText
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}

// MARK: - Computed Properties & Subviews
extension WeekDayView {
    private var dayOfWeekShort: some View {
        ScalableTextView(
            bold: true,
            text: day.dayOfWeekShort,
            baseFontSize: 20,
            sizeMultiplier: 1.0,
            maxFontSize: 21
        )
        .foregroundStyle(day.isWeekend ? .red : settingVModel.backgroundColor() == .dark ? .white : .black)
    }

    /// ✅ Show the **icon first** if available, then switch to the day number when clicked
    @ViewBuilder
    private var createDayText: some View {
        VStack {
            if selected && (day.status != nil && day.status != Status.none){
                background
                    .foregroundStyle(day.status?.color ?? .clear)
                    .frame(height: 120)
            } else {
                    ScalableTextView(
                        bold: true,
                        text: "\(day.dayOfMonth ?? 0)",
                        baseFontSize: 25,
                        sizeMultiplier: 1.0,
                        maxFontSize: 28
                    )
                    .foregroundStyle(day.isToday ? .red : isDateOlderThanToday(day.date) ? .gray : day.isWeekend ? .red : settingVModel.backgroundColor() == .dark ? .white : .black )
                    .frame(maxWidth: .infinity, minHeight: 120)
                
            }
            // ✅ Show Different Colors for Events (Routines & Reminders)
            if hasBothEvents {
                Capsule().fill(LinearGradient(colors: [AppConstants.Colors.routine, AppConstants.Colors.reminder], startPoint: .leading, endPoint: .trailing)).frame(width: 50, height: 10) // Both
            } else if hasReminders {
                Capsule().fill(.purple).frame(width: 50, height: 10) // Reminders
            } else if hasRoutines {
                Capsule().fill(.green).frame(width: 50, height: 10) // Routines
            } else {
                Capsule().fill(.clear).frame(width: 50, height: 10) // Routines
            }
        }
    }
    /// Function to check if a date is older than the current date
        private func isDateOlderThanToday(_ date: Date) -> Bool {
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: Date()) // Current date without time components
            let inputDate = calendar.startOfDay(for: date) // Input date without time components
            return inputDate < today
    }

    /// ✅ Fix: Ensure a valid icon is always returned
    private var background: some View {
        return ScalableImageView(imageName: day.status?.getStatusIconName ?? "", baseSize: 120, sizeMultiplier: 1.0, maxSize: 120)
    }

    /// ✅ Determines if **both reminders & routines exist**
    private var hasBothEvents: Bool {
        !activities.isEmpty && !routines.isEmpty
    }

    /// ✅ Determines if **only reminders exist**
    private var hasReminders: Bool {
        !activities.isEmpty && routines.isEmpty
    }

    /// ✅ Determines if a routine marker should appear for this day (past, present, or future).
    /// A marker is shown if:
    /// 1. The weekday matches the routine's selected days.
    /// 2. The day falls within the routine's start and end dates (inclusive).
    /// ✅ This allows the marker to be shown for both active and completed routines.
    private var hasRoutines: Bool {
        routines.contains { activity in
            // Unwrap the associated routine model
            guard let routine = activity.routine else { return false }

            // Extract values
            let selectedDays = routine.selectedDays               // e.g., "1,7" for Sunday and Saturday
            let startDate = calendar.startOfDay(for: routine.startDate)
            let endDate = calendar.startOfDay(for: routine.endDate ?? Date()) // Defaults to today if missing

            // The day being rendered
            let currentDay = calendar.startOfDay(for: day.date)
            let currentWeekday = String(calendar.component(.weekday, from: currentDay)) // Get weekday as string

            // Check if this date is in the selectedDays string (e.g., "1,3,7" contains "7")
            let isMatchingWeekday = selectedDays.contains(currentWeekday)

            // Check if the current day is within the range of the routine's duration
            let isWithinRange = currentDay >= startDate && currentDay <= endDate

            // ✅ Only show marker if both conditions are met
            return isMatchingWeekday && isWithinRange
        }
    }

    
}
