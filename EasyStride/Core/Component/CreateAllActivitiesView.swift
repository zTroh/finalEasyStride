//
//  CreateAllActivitiesView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/23/24.
//

import SwiftUI

// MARK: - CreateAllActivitiesView
/// A view for managing the display of reminders with an animated toggle button.
struct CreateAllActivitiesView: View {
    // MARK: - Properties
    /// A binding property to toggle the visibility of reminders.
    @Binding var displayReminder: Bool
    var color: Color
    // MARK: - Body
    var body: some View {
        VStack(alignment: .trailing, spacing: 30) {
            // Button to toggle the `displayReminder` state with animation.
            Button {
                withAnimation {
                    triggerVibration(for: .impactOccurred)
                    displayReminder.toggle()
                }
            } label: {
                // Icon representation of the button.
                AddNewTaskButtonView(iconName: "plus.circle.fill",color: color)
                    
            }
        }
    }
}

// MARK: - Preview
/// Preview for the `CreateAllActivitiesView` to test its functionality.
#Preview {
    // Preview with a bound `displayReminder` value.
    CreateAllActivitiesView(displayReminder: .constant(true), color: .blue)
}
