//
//  SectionTaskView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 12/3/24.
//
import SwiftUI
import SwiftData

// MARK: - SectionTaskView
/// The main view displaying a sectioned task interface with navigation links to various task-related views.
struct SectionTaskView: View {
    @Environment(\.presentationMode) var presentationMode // Access the environment variable for dismissing the view.
    @Environment(SettingViewModel.self) private var settingsViewModel
    let gridItem:[GridItem] = Array(repeating: GridItem(.flexible(), spacing: 20), count: 2)
    @Query var categories: [CategoryModel]
    var body: some View {
        NavigationStack { // Provides navigation capabilities for managing navigation links.
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 20) {
                    // Title of the Task Section
                    // Grid of Navigation Links
                    LazyVGrid(
                        columns: gridItem, // Two columns with flexible spacing.
                        spacing: 20 // Vertical spacing between rows.
                    ) {
                        // Navigation Link to Today's Tasks
                        NavigationLink(destination: TodayTasksView(showEditButton: false)) {
                            TaskButtonView(icon: AppConstants.IconNames.star, iconColor: .yellow, title: "Today")
                        }
                        // Navigation Link to Reminders
                        NavigationLink(destination: ReminderView()) {
                            TaskButtonView(icon: AppConstants.IconNames.calendar, iconColor: .purple, title: "Reminder")
                        }
                        // Navigation Link to Routine Activities
                        NavigationLink(destination: RoutinedActivityView()) {
                            TaskButtonView(icon: AppConstants.IconNames.clipboard, iconColor: .green, title: "Routine")
                        }
                        // Navigation Link to Deleted Tasks
                        NavigationLink(destination: DeletedTasksView()) {
                            TaskButtonView(icon: AppConstants.IconNames.trashCan, iconColor: .red, title: "Deleted")
                        }

                    }
                     // Pushes content to the top of the screen.
                    Divider()
                    ForEach(categories) { category in
                        HStack(spacing: AppConstants.Spacing.medium) {
                            // Icon View
                            CategoryIconView(iconName: category.icon, color: getTextColor(for: Color(hex: category.colorHex) ?? .white))
                            CategoryTitleView(title: category.name, color: getTextColor(for: Color(hex: category.colorHex) ?? .white))
                            Spacer()
                            SettingSectionIconView(iconName: AppConstants.IconNames.chevronRight, color: getTextColor(for: Color(hex: category.colorHex) ?? .white))
                            // Title View
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                        .background(Color(hex: category.colorHex) ?? .gray)
                        .cornerRadius(AppConstants.Sizes.cornerRadius)
                        .shadow(color: .white, radius: 2, x: 0, y: 0)
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Tasks")
            .customNavigationBarColor(titleColor: UIColor(settingsViewModel.selectedAccentColor))
            .toolbar {
//                ToolbarItem(placement: .topBarTrailing) { // Toolbar button on the top-right corner.
//                    SubNavigationCloseButtonView(presentationMode: presentationMode, color: settingsViewModel.selectedAccentColor)
//                }
                
            }
        }
    }
}

#Preview {
    SectionTaskView() // Preview of the main view in the Xcode canvas.
}
