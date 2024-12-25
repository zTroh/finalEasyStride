//
//  SelectDaysOfTheWeekView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.

import SwiftUI

/// A view that allows users to select or deselect days of the week.
/// Displays buttons for each day, and highlights selected days in green.
struct SelectDaysOfTheWeekView: View {
    // MARK: - Properties

    /// A binding to a set of selected days. Updates dynamically as the user interacts with the buttons.
    @Binding var selectedDays: Set<DayOfWeek>

    // MARK: - Body
    var body: some View {
        HStack {
            // Iterate through all cases of `DayOfWeek` to create a button for each day
            ForEach(DayOfWeek.allCases, id: \.self) { day in
                Button(action: {
                    toggleDaySelection(day)
                }) {
                    SmallStringButtonView(
                        title: day.day, // Display the name of the day
                        color: selectedDays.contains(day) ? Color.green : Color.white // Highlight if selected
                    )
                    .frame(maxWidth: .infinity) // Ensure even spacing
                    .cornerRadius(5) // Rounded corners for better UI
                }
                .buttonStyle(BorderlessButtonStyle()) // Avoid default button styling
            }
        }
        .padding(.horizontal) // Add padding for layout consistency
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
    SelectDaysOfTheWeekView(selectedDays: .constant(Set<DayOfWeek>([.monday, .wednesday])))
}

