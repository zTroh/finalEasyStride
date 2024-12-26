//
//  SectionTaskView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 12/3/24.
//
import SwiftUI

// MARK: - SectionTaskView
/// The main view displaying a sectioned task interface with navigation links to various task-related views.
struct SectionTaskView: View {
    @Environment(\.presentationMode) var presentationMode // Access the environment variable for dismissing the view.
    
    var body: some View {
        NavigationView { // Provides navigation capabilities for managing navigation links.
            VStack(alignment: .leading, spacing: 20) {
                // Title of the Task Section
                Text("Tasks")
                    .font(.largeTitle) // Large title for emphasis.
                    .fontWeight(.bold) // Bold text to highlight the title.
                    .padding(.horizontal) // Horizontal padding for spacing.

                // Grid of Navigation Links
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: 20), count: 2), // Two columns with flexible spacing.
                    spacing: 20 // Vertical spacing between rows.
                ) {
                    // Navigation Link to Today's Tasks
                    NavigationLink(destination: TodayTasksView()) {
                        TaskButton(icon: "star.fill", iconColor: .yellow, title: "Today")
                    }
                    // Navigation Link to Reminders
                    NavigationLink(destination: ReminderView()) {
                        TaskButton(icon: "calendar", iconColor: .purple, title: "Reminder")
                    }
                    // Navigation Link to Routine Activities
                    NavigationLink(destination: RoutinedActivityView()) {
                        TaskButton(icon: "arrow.triangle.2.circlepath.doc.on.clipboard", iconColor: .green, title: "Routine")
                    }
                    // Navigation Link to Deleted Tasks
                    NavigationLink(destination: DeletedTasksView()) {
                        TaskButton(icon: "trash.fill", iconColor: .red, title: "Deleted")
                    }
                }
                .padding(.horizontal) // Padding around the grid.
                Spacer() // Pushes content to the top of the screen.
            }
            .background(Color(UIColor.systemGroupedBackground).ignoresSafeArea()) // Background color matches grouped system background.
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { // Toolbar button on the top-right corner.
                    Button {
                        presentationMode.wrappedValue.dismiss() // Dismiss the view when the button is tapped.
                    } label: {
                        SubHeaderIconView(iconName: AppConstants.IconNames.exitXmark) // Exit icon button.
                    }
                }
            }
        }
    }
}

// MARK: - TaskButton Component
/// A reusable component representing an individual task button with an icon and title.
struct TaskButton: View {
    var icon: String // System name for the button's icon.
    var iconColor: Color // Color of the icon.
    var title: String // Title displayed below the icon.

    var body: some View {
        VStack {
            // Icon View
            HeaderIconVie(iconName: icon, color: iconColor)
            // Title View
            HeaderTitleVie(title: title, color: .black)
        }
        .frame(maxWidth: .infinity, minHeight: 150) // Flexible width and fixed minimum height.
        .background(Color.white) // White background for contrast.
        .cornerRadius(10) // Rounded corners for aesthetics.
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2) // Subtle shadow for a raised look.
    }
}

// MARK: - Supporting Views for TaskButton

/// View displaying the icon inside the task button.
struct HeaderIconVie: View {
    var iconName: String // Name of the system icon.
    var color: Color // Icon color.

    var body: some View {
        Image(systemName: iconName)
            .font(.system(size: 40)) // Large icon size.
            .foregroundColor(color) // Apply the specified color.
            .padding() // Padding around the icon.
    }
}

/// View displaying the title inside the task button.
struct HeaderTitleVie: View {
    var title: String // Title text.
    var color: Color // Title color.

    var body: some View {
        Text(title)
            .font(.headline) // Headline font for emphasis.
            .foregroundColor(color) // Apply the specified color.
    }
}

// MARK: - Exit Button Component
/// A custom exit button for dismissing the current view.
fileprivate struct ExiteButton: View {
    @Environment(\.presentationMode) var presentationMode // Environment variable for dismissing the view.
    
    var body: some View {
        Button {
            presentationMode.wrappedValue.dismiss() // Dismiss the view when tapped.
            print("......gg") // Debug log for the button press.
        } label: {
            SubHeaderIconView(iconName: AppConstants.IconNames.exitXmark) // Exit icon view.
        }
    }
}

#Preview {
    SectionTaskView() // Preview of the main view in the Xcode canvas.
}
