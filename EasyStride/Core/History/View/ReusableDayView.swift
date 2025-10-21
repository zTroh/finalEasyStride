//
//  ReusableDayView.swift
//  EasyStride
//
//  Created by Zlanny on 8/2/25.
//

import SwiftUI
import SwiftData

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
		SubHeaderTextView(title: day.dayOfWeekShort, color: selectedDay == day ||
			day.isToday ? settingVModel.selectedAccentColor : day.isWeekend && settingVModel.colorOfTheWeekEnd ? settingVModel.selectedAccentColor : nil)
    }
    
    /// Main content layout for day cell
    private var dayContent: some View {
        VStack {
            if let dayNum = day.dayOfMonth {
                ZStack(alignment: .bottom) {
                    if selected && hasStatus {
                        ScalableTextView(
                            bold: isSelected || selectedDay == day || day.isToday ? true : false,
                            text: "\(dayNum)",
                            baseFontSize: 16,
                            maxFontSize: 26
                        )
                        .lineLimit(1)
                        .foregroundStyle(.clear)
                        background
                            .foregroundStyle(day.status?.color ?? .clear)
                        .modifier(GlassEffectIfAvailableModifier(color: Color.clear))
                    } else {
                        ZStack {
                            background
                                .foregroundStyle(Color.clear)
                            
                            ScalableTextView(
								bold: isSelected || selectedDay == day || day.isToday ? true : false,
                                text: "\(dayNum)",
                                baseFontSize: 16,
                                maxFontSize: 26
                            )
                            .lineLimit(1)
                            .foregroundStyle(isSelected || selectedDay == day ? settingVModel.selectedAccentColor : textColor)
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
                        .padding(.horizontal, AppConstants.Padding.small)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: 100)
        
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
        } else if isDateOder(firstDate: day.date) && day.isWeekend && settingVModel.colorOfTheWeekEnd {
            return settingVModel.selectedAccentColor
        } else if isDateOder(firstDate: day.date) {
            return .gray
        } else if day.isWeekend && settingVModel.colorOfTheWeekEnd {
            return settingVModel.selectedAccentColor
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

#Preview {
    // Create a mock EasyStride for the current day
    let mockDay = EasyStride(
        date: Date(),
        dayOfMonth: Calendar.current.component(.day, from: Date()),
        status: .neutral,
        dateMarked: Date()
    )
    // Create mock view models
    let settingVM = SettingViewModel()
    let mainVM = MainViewModel()
    let historyVM = HistoryViewModel(settingViewModel: SettingViewModel())
    ReusableDayView(day: mockDay, selectedDay: .constant(mockDay), activities: [], routines: [])
}

