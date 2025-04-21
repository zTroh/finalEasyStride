//
//  SectionTaskView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 12/3/24.
//
fileprivate enum SectionTaskRoute: Hashable {
    case today
    case reminder
    case routine
    case deleted
    case category(CategoryModel)
}

import SwiftUI
import SwiftData

// MARK: - SectionTaskView
struct SectionTaskView: View {
    @Environment(\.presentationMode) var presentationMode
    @Environment(SettingViewModel.self) private var settingsViewModel
    @Query var categories: [CategoryModel]

    @State private var path: [SectionTaskRoute] = []

    let gridItem: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: 20), count: 2)

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
                    quickAccess
                    Divider()
                    // MARK: - Category List
                    ForEach(categories) { category in
                        CategoryCellsView(category: category, path: $path)
                    }

                }
                .padding()
            }
            .navigationTitle("Tasks")
            .customNavigationBarColor(titleColor: UIColor(settingsViewModel.selectedAccentColor))
            .navigationDestination(for: SectionTaskRoute.self) { route in
                switch route {
                case .today:
                    TodayTasksView(showEditButton: false)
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
}

extension SectionTaskView {
    var quickAccess: some View {
        // MARK: - Quick Access Grid
        LazyVGrid(columns: gridItem, spacing: 20) {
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

fileprivate struct CategoryCellsView: View {
    let category: CategoryModel
    @Binding var path: [SectionTaskRoute]
    
    var body: some View {
        Button {
            path.append(.category(category))
        } label: {
            HStack(spacing: AppConstants.Spacing.medium) {
                SettingSectionIconView(iconName: category.icon, color: getTextColor(for: Color(hex: category.colorHex) ?? .white))
                CategoryTitleView(title: category.name, color: getTextColor(for: Color(hex: category.colorHex) ?? .white))
                Spacer()
                Image(systemName: AppConstants.IconNames.chevronRight)
                    .foregroundStyle(getTextColor(for: Color(hex: category.colorHex) ?? .white))
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .background(Color(hex: category.colorHex) ?? .gray)
            .cornerRadius(AppConstants.Sizes.cornerRadius)
        }
        }

}

fileprivate struct TaskShortcutButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: {
            triggerVibration(for: .impactOccurred)
            action()
        }) {
            TaskButtonView(icon: icon, iconColor: color, title: title)
        }
    }
}
