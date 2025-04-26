//
//  SectionTaskView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 12/3/24.
//
import SwiftUI
import SwiftData

// MARK: - Enum for Routing
/// Enum to define all possible destinations within the SectionTaskView navigation stack.
fileprivate enum SectionTaskRoute: Hashable {
    case today
    case reminder
    case routine
    case deleted
    case category(CategoryModel)
}

// MARK: - Main Section Task View
struct SectionTaskView: View {
    @Environment(\.presentationMode) var presentationMode
    @Environment(SettingViewModel.self) private var settingsViewModel
    @Query var categories: [CategoryModel]

    @State private var path: [SectionTaskRoute] = [] // Used to programmatically control navigation path

    private let gridItems: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: AppConstants.Spacing.medium), count: 2)

    var body: some View {
        NavigationStack(path: $path) {
            List {
                // Quick access buttons
                Section {
                    quickAccessSection
                }                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)

                // Dynamic list of categories
                Section(header: HeaderTitleView(title: "Categories", bold: true)) {
                    if categories.isEmpty {
                        ContentUnavailableView(
                            "No Categories Available",
                            systemImage: "square.stack.3d.up.slash",
                            description: Text("You haven't added any categories yet. Start by creating your first one!")
                        )
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    } else {
                        ForEach(categories) { category in
                            CategoryCellsView(category: category, path: $path)
                                .swipeActions {
                                    Button(role: .destructive) {
                                        withAnimation {
                                            triggerVibration(for: .impactOccurred)
                                            // deleteCategory(category)
                                        }
                                    } label: {
                                        SettingSectionIconView(iconName: AppConstants.IconNames.trashCan)
                                    }
                                    
                                    Button {
                                        withAnimation {
                                            triggerVibration(for: .impactOccurred)
                                            // editCategory(category)
                                        }
                                    } label: {
                                        SettingSectionIconView(iconName: AppConstants.IconNames.edit)
                                    }
                                }
                        }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)                    }
                }
            }
            .listStyle(.grouped)
            .scrollContentBackground(.hidden)
            .navigationTitle("Tasks")
            .customNavigationBarColor(titleColor: UIColor(settingsViewModel.selectedAccentColor))
            .navigationDestination(for: SectionTaskRoute.self) { route in
                switch route {
                case .today:
                    TodayTasksView(showExitButton: false)
                case .reminder:
                    ReminderView()
                case .routine:
                    RoutinedActivityView()
                case .deleted:
                    DeletedTasksView()
                case .category(let category):
                    CategoriesMainView(category: category)
                }
            }
        }
    }

    // MARK: - Quick Access Grid Section
    private var quickAccessSection: some View {
        LazyVGrid(columns: gridItems, spacing: AppConstants.Spacing.medium) {
            TaskShortcutButton(icon: AppConstants.IconNames.star, title: "Today", color: .yellow) {
                path.append(.today)
            }
            TaskShortcutButton(icon: AppConstants.IconNames.calendar, title: "Reminder", color: .purple) {
                path.append(.reminder)
            }
            TaskShortcutButton(icon: AppConstants.IconNames.clipboard, title: "Routine", color: .green) {
                path.append(.routine)
            }
            TaskShortcutButton(icon: AppConstants.IconNames.trashCan, title: "Deleted", color: .red) {
                path.append(.deleted)
            }
        }
    }
}

// MARK: - Category Cell View
fileprivate struct CategoryCellsView: View {
    let category: CategoryModel
    @Binding var path: [SectionTaskRoute]

    var body: some View {
        Button {
            triggerVibration(for: .impactOccurred)
            path.append(.category(category))
        } label: {
            HStack(spacing: AppConstants.Spacing.medium) {
                SettingSectionIconView(
                    iconName: category.icon,
                    color: getTextColor(for: Color(hex: category.colorHex) ?? .white)
                )
                CategoryTitleView(
                    title: category.name,
                    color: getTextColor(for: Color(hex: category.colorHex) ?? .white)
                )
                Spacer()
                Image(systemName: AppConstants.IconNames.chevronRight)
                    .foregroundStyle(getTextColor(for: Color(hex: category.colorHex) ?? .white))
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(hex: category.colorHex) ?? .gray)
            .cornerRadius(AppConstants.Sizes.cornerRadius)
            .contentShape(Rectangle()) // Improves tap target
        }
        .buttonStyle(.plain) // Prevents default button tap animation
    }
}

// MARK: - Shortcut Grid Buttons
fileprivate struct TaskShortcutButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button {
            triggerVibration(for: .impactOccurred)
            action()
        } label: {
            TaskButtonView(icon: icon, iconColor: color, title: title)
        }
        .buttonStyle(.plain)
    }
}
