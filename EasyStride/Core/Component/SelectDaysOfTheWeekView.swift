//
//  SelectDaysOfTheWeekView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.

import SwiftUI

private extension WeekStart {
    var asDayOfWeek: DayOfWeek {
        switch self {
        case .sunday: return .sunday
        case .monday: return .monday
        }
    }
}

/// A view that allows users to select or deselect days of the week.
/// Displays buttons for each day, and highlights selected days in green.
struct SelectDaysOfTheWeekView: View {
    // MARK: - Bindings
    /// A binding to a set of selected days. Updates dynamically as the user interacts with the buttons.
    @Binding var selectedDays: Set<DayOfWeek>
    
    // MARK: - State
    var weekStart: WeekStart
    var color: Color = Color.green
    var colorTheBox: Color
    var enableVibration: Bool = true
    // MARK: - Body
    var body: some View {
        HStack {
            // Iterate through all cases of `DayOfWeek` to create a button for each day
            
            ForEach(DayOfWeek.ordered(by: weekStart.asDayOfWeek))  { day in
                if #available(iOS 26.0, *) {
                    Button(action: {
                        if enableVibration {
                            triggerVibration(for: .impactOccurred)
                        }
                        toggleDaySelection(day)
                    }) {
                        SmallStringButtonView(
                            title: day.shortDayNames.capitalized)
                        .padding(.vertical)
                        .frame(maxWidth: .infinity)
                        .modifier(GlassEffectIfAvailableModifier(color: selectedDays.contains(day) ? color : .clear))
                        .foregroundStyle(selectedDays.contains(day) ? getTextColor(for:  color): colorTheBox)
                    }
                } else {
                    Button(action: {
                                        if enableVibration {
                                            triggerVibration(for: .impactOccurred)
                                        }
                                        toggleDaySelection(day)
                                    }) {
                                        SmallStringButtonView(
                                            title: day.shortDayNames.capitalized, // Display the name of the day
                                            color: selectedDays.contains(day) ? getTextColor(for:  color) : colorTheBox // Highlight if selected
                                        )
                                        .padding(.vertical)
                                        .frame(maxWidth: .infinity) // Ensure even spacing
                                        .background(selectedDays.contains(day) ? color : Color.gray.opacity(0.2))
                                        .cornerRadius(AppConstants.Sizes.cornerRadius) // Rounded corners for better UI
                                    }
                                    .buttonStyle(BorderlessButtonStyle()) // Avoid default button styling
                }

            }
        }
    }
    
    // MARK: - Helper Methods
    
    /// Toggles the selection state of a day.
    /// - Parameter day: The day to toggle.
    private func toggleDaySelection(_ day: DayOfWeek) {
        if selectedDays.contains(day) {
            selectedDays.remove(day) // Remove if already selected
        } else {
            selectedDays.insert(day) // Add if not selected
        }
    }
}

// MARK: - Preview
#Preview {
    // Example with a preselected set of days for preview purposes
    SelectDaysOfTheWeekView(selectedDays: .constant(Set<DayOfWeek>([.monday, .wednesday])), weekStart: .sunday, colorTheBox: .red, enableVibration: false)
}

