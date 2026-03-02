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

		AutoScroolDaysWeekTexView(title: day.dayOfWeekShort, color: selectedDay == day || (
			day.isToday && selectedDay == nil
		   ) ? settingVModel.selectedAccentColor : day.isWeekend && settingVModel.colorOfTheWeekEnd ? settingVModel.selectedAccentColor : nil
	   )

    }
    
    /// Creates the main display: either the day number, or the special status icon.
    @ViewBuilder
    private var createDayContent: some View {
        VStack {
            if selected && (day.status != nil && day.status != Status.none) {
                ZStack {
                    // Show special status icon if selected and has a custom status
                    // Otherwise, show the day number (1,2,3..)
                    ScalableTextView(
                        bold: true,
                        text: "\(day.dayOfMonth ?? 0)",
                        baseFontSize: 25,
                        maxFontSize: 28
                    )
                    .foregroundStyle(.clear)
                    .frame(maxWidth: .infinity, minHeight: 120)
                    background
                        .foregroundStyle(day.status?.color ?? .clear)
                        .modifier(GlassEffectIfAvailableModifier(color: Color.clear))
                }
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
        } else if isDateOder(firstDate: day.date) && day.isWeekend && settingVModel.colorOfTheWeekEnd {
            return settingVModel.selectedAccentColor
        } else if isDateOder(firstDate: day.date) {
            return .gray
        } else if day.isWeekend && day.isWeekend && settingVModel.colorOfTheWeekEnd {
            return  settingVModel.selectedAccentColor
        }
		// Default color based on background settings and color scheme
		if settingVModel.changeBackgroundColorOnSwipe {
			// Use the helper to derive a contrasting text color for the current background
			return getTextColor(for: settingVModel.backgroundColorf)
		} else {
			// If using system background, pick based on scheme; otherwise derive from selected background
			if settingVModel.selectedBackgroundColor == .system {
				return colorScheme == .dark ? .white : .black
			} else {
				return settingVModel.backgroundColor() == .dark ? .white : .black
			}
		}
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
        return ScalableImageView(imageName: day.status?.getStatusIconName ?? "", baseSize: 100, sizeMultiplier: 1.0, maxSize: 100)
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

