import SwiftUI
import SwiftData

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

//.................................................................
/// Reusable Day Cell View used in both Monthly and Weekly views.
/// Supports:
/// - Status background
/// - Select/deselect behavior
/// - Custom indicator shape (circle or capsule)
/// - Activity highlighting
struct ReusableDayView: View {
    // MARK: - External Dependencies
    var day: EasyStride
    @Binding var selectedDay: EasyStride?
    var activities: [ActivityTaskModel]
    var routines: [RoutineDataModel]
    var useCircleIndicator: Bool = true
    var allowDeselectOnTap: Bool = true
    var autoSelectOnTap: Bool = false
    var showsBorderIfToday: Bool = true
    
    // MARK: - Environment
    @Environment(SettingViewModel.self) private var settingVModel
    @Environment(\.colorScheme) private var colorScheme
    
    // MARK: - Internal State
    @State private var selected: Bool = true
    private let calendar = Calendar.current
    
    var body: some View {
        Button {
            withAnimation {
                if settingVModel.inAppHaptics {
                    triggerVibration(for: .impactOccurred)
                }
                
                selected.toggle()
                
                if allowDeselectOnTap {
                    selectedDay = (selectedDay?.id == day.id) ? nil : day
                } else if autoSelectOnTap {
                    selectedDay = day
                }
            }
        } label: {
            VStack {
                if !useCircleIndicator {
                    dayOfWeekShort
                }
                dayContent
            }
        }
        .onDisappear {
            selected = true
        }
    }
    /// Displays the abbreviated day of the week ("Mon", "Tue", etc.)
    private var dayOfWeekShort: some View {
        ScalableTextView(
            bold: false,
            text: day.dayOfWeekShort,
            baseFontSize: 20,
            sizeMultiplier: 1.0,
            maxFontSize: 21
        )
        .foregroundStyle(selectedDay == day || (day.isToday && selectedDay == nil) ? settingVModel.selectedAccentColor : textColor)
    }
    
    /// Main content layout for day cell
    private var dayContent: some View {
        VStack {
            if let dayNum = day.dayOfMonth {
                ZStack(alignment: .bottom) {
                    if selected && hasStatus {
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
                            .foregroundStyle(isSelected ? settingVModel.selectedAccentColor : textColor)
                        }
                    }
                }
                
                // Marker
                if useCircleIndicator {
                    Circle()
                        .fill(getCapsuleColor)
                        .frame(height: 10, alignment: .bottom)
                } else {
                    Capsule()
                        .fill(getCapsuleColor)
                        .frame(maxWidth: .infinity, maxHeight: 5)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: 80)
    }
    
    // MARK: - Indicator color logic
    private var getCapsuleColor: LinearGradient {
        if hasBothEvents {
            return LinearGradient(colors: [AppConstants.Colors.routine, AppConstants.Colors.reminder], startPoint: .leading, endPoint: .trailing)
        } else if hasReminders {
            return LinearGradient(colors: [AppConstants.Colors.reminder], startPoint: .leading, endPoint: .trailing)
        } else if hasRoutines {
            return LinearGradient(colors: [AppConstants.Colors.routine], startPoint: .leading, endPoint: .trailing)
        } else {
            return LinearGradient(colors: [.clear], startPoint: .leading, endPoint: .trailing)
        }
    }
    
    private var isSelected: Bool {
        selectedDay?.id == day.id
    }
    
    private var hasStatus: Bool {
        selected && (day.status != nil && day.status != Status.none)
    }
    
    private var textColor: Color {
        if day.isToday {
            return settingVModel.selectedAccentColor
        } else if isDateOder(firstDate: day.date) && day.isWeekend {
            return .red
        } else if isDateOder(firstDate: day.date) {
            return .gray
        } else if day.isWeekend {
            return .red
        }
        return settingVModel.selectedBackgroundColor == .system
        ? (colorScheme == .dark ? .white : .black)
        : (settingVModel.backgroundColor() == .dark ? .white : .black)
    }
    
    private var remindersOnDay: [ActivityTaskModel] {
        activities.filter {
            $0.taskType == .reminder && calendar.isDate($0.startDate, inSameDayAs: day.date)
        }
    }
    
    private var spontaneous: [ActivityTaskModel] {
        activities.filter {
            $0.regular && calendar.isDate($0.startDate, inSameDayAs: day.date)
        }
    }
    
    private var routinesOnDay: [ActivityTaskModel] {
        activities.filter { $0.taskType == .routine }
    }
    
    private var hasBothEvents: Bool {
        !remindersOnDay.isEmpty && hasRoutinesOrActivities()
    }
    
    private var hasRoutines: Bool {
        hasRoutinesOrActivities() || !spontaneous.isEmpty
    }
    
    private var hasReminders: Bool {
        !remindersOnDay.isEmpty && !hasRoutinesOrActivities()
    }
    
    func hasRoutinesOrActivities() -> Bool {
        let currentDay = calendar.startOfDay(for: day.date)
        let weekday = calendar.component(.weekday, from: currentDay)
        
        for activity in routinesOnDay {
            if calendar.isDate(activity.startDate, inSameDayAs: currentDay) {
                return true
            }
            
            if let routine = activity.routine {
                let selectedDays = Set(routine.selectedDays.split(separator: ",").compactMap { Int($0) })
                let start = calendar.startOfDay(for: routine.startDate)
                let end = calendar.startOfDay(for: routine.endDate ?? .distantFuture)
                
                if selectedDays.contains(weekday) && currentDay >= start && currentDay <= end {
                    return true
                }
            }
        }
        
        for routine in routines {
            let selectedDays = Set(routine.selectedDays.split(separator: ",").compactMap { Int($0) })
            let start = calendar.startOfDay(for: routine.startDate)
            let end = calendar.startOfDay(for: routine.endDate ?? .distantFuture)
            
            if selectedDays.contains(weekday) && currentDay >= start && currentDay <= end {
                return true
            }
        }
        
        return false
    }
    
    private var background: some View {
        ScalableImageView(imageName: day.status?.getStatusIconName ?? "", baseSize: 50, sizeMultiplier: 1.0, maxSize: 50)
    }
}
