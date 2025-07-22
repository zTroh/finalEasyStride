//
//  SectionTaskView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 12/3/24.
//
import SwiftUI
import SwiftData

// MARK: - Enum for Navigation Destinations
/// Defines all possible navigation routes within the SectionTaskView.
fileprivate enum SectionTaskRoute: Hashable {
    case today
    case reminder
    case routine
    case deleted
    case category(CategoryModel) // Navigate into a specific category
    case addCategory

}

// MARK: - SectionTaskView
/// The main view displaying quick access shortcuts and a list of categories.
struct SectionTaskView: View {
    // MARK: - Environment & Data
    // MARK: - Environment Objects
    @Environment(MainViewModel.self) private var mainVModel
    @Environment(HistoryViewModel.self) private var historyVModel
    @Environment(\.presentationMode) var presentationMode
    @Environment(SettingViewModel.self) private var settingsViewModel
    @Environment(\.modelContext) private var modelContext: ModelContext
    @Environment(\.colorScheme) private var colorScheme
    
    @Query(filter: CategoryModel.returnAllCategories()) private var categories: [CategoryModel] // Fetches all categories
    @Query(filter: ActivityTaskModel.allCurrentActivityiesWithSpontaneous()) private var activities: [ActivityTaskModel]
    
    // MARK: - State
    @State private var addVModal: AddActivityModelView = .init()
    @State private var path: [SectionTaskRoute] = [] // Navigation stack path
    @State private var redoCategory: CategoryModel? // Temporarily holds a deleted category for undo
    @State private var redoTimer: Timer? // Timer to auto-dismiss redo option
    @State private var viewState: TodayTasksViewState = .idle // View state for redo UI
    @State private var alert: AppAlert?

    private let gridItems = Array(repeating: GridItem(.flexible(), spacing: AppConstants.Spacing.medium), count: 2)

    // MARK: - Body
    var body: some View {
        NavigationStack(path: $path) {
            ZStack(alignment: .bottom) {
                List {
                    quickAccessSection
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    
                    categoriesSection
                        .onDisappear {
                            viewState = .idle
                            redoTimer?.invalidate()
                        }
                }
                .listStyle(.grouped)
                .scrollContentBackground(.hidden)
                
                // Floating Redo Button at bottom
                RedoButtonView(viewState: $viewState, timer: $redoTimer) {
                    undoDeleteCategory()
                }
            }
            .navigationTitle("Tasks")
            
            .customNavigationBarColor(titleColor: UIColor(settingsViewModel.selectedAccentColor))
            .navigationDestination(for: SectionTaskRoute.self) { route in
                switch route {
                case .today:
                    TodayTasksView(mainVModel: mainVModel, settingVModel: settingsViewModel, historyVModel: historyVModel, colorScheme: colorScheme, modelContext: modelContext, showExitButton: false)
                case .reminder:
                    ReminderView(activities: activities)
                case .routine:
                    RoutinedActivityView(activities: activities)
                case .deleted:
                    DeletedTasksView()
                case .category(let category):
                    CategoriesMainView(category: category, activities: activities)
                case .addCategory:
                    SFCategorySelectionView(addVModal: addVModal, modelContext: modelContext)
                }
            }
        }
        .accentColor( settingsViewModel.selectedAccentColor)
        
    }
}

// MARK: - Quick Access Section (Today / Reminder / Routine / Deleted)
extension SectionTaskView {
    private var quickAccessSection: some View {
        Section {
            LazyVGrid(columns: gridItems, spacing: AppConstants.Spacing.medium) {
                TaskShortcutButton(icon: AppConstants.IconNames.star, title: "Today", color: .yellow, backgroundColor: .yellow, enableVibration: settingsViewModel.inAppHaptics) {
                    path.append(.today)
                }
                TaskShortcutButton(icon: AppConstants.IconNames.calendar, title: "Reminder", color: .purple, backgroundColor: AppConstants.Colors.reminder, enableVibration: settingsViewModel.inAppHaptics) {
                    path.append(.reminder)
                }
                TaskShortcutButton(icon: AppConstants.IconNames.clipboard, title: "Routine", color: .green, backgroundColor: AppConstants.Colors.routine, enableVibration: settingsViewModel.inAppHaptics) {
                    path.append(.routine)
                }
                TaskShortcutButton(icon: AppConstants.IconNames.trashCan, title: "Delete", color: .red, backgroundColor: .red, enableVibration: settingsViewModel.inAppHaptics) {
                    path.append(.deleted)
                }
            }
        }
    }
}

// MARK: - Dynamic Categories Section
extension SectionTaskView {
    private var categoriesSection: some View {
        Section(header:
                    HStack {
            HeaderTitleView(title: "Categories", bold: true)
            Spacer()
            Button {
                path.append(.addCategory)
            } label: {
                HeaderIconGradientView(iconName: AppConstants.IconNames.pluscircle)
            }

        }) {
            if categories.isEmpty {
                // Display when no categories exist
                ContentUnavailableView(
                    "No Categories Available",
                    systemImage: "square.stack.3d.up.slash",
                    description: Text("Tap to add a new category.")
                )
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .onTapGesture {
                    path.append(.addCategory)
                }
            } else {
                // List each category with swipe-to-delete
                ForEach(categories) { category in
                    CategoryCellsView(category: category, path: $path, enbleVibration: settingsViewModel.inAppHaptics)
                        .swipeActions {
                            Button(role: .destructive) {
                                withAnimation {
                                    if settingsViewModel.inAppHaptics {
                                        triggerVibration(for: .impactOccurred)
                                    }
                                    deleteCategory(category)
                                }
                            } label: {
                                HStack {
                                    MainIconView(iconName: AppConstants.IconNames.trashCan)
                                }
                            }
                            // Edit reminder
                            Button {
                                withAnimation {
                                    if settingsViewModel.inAppHaptics {
                                        triggerVibration(for: .impactOccurred)
                                    }
                                    editieCategory(category)
                                }
                            } label: {
                                HStack {
                                    MainIconView(iconName: AppConstants.IconNames.edit)
                                }
                            }
                        }

                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }
            }
        }
    }
}

// MARK: - Redo Logic for Undoing Category Deletion
extension SectionTaskView {
    /// Deletes the selected category and prepares it for undo with animation and haptic feedback.
    private func deleteCategory(_ category: CategoryModel) {
        withAnimation {
            // Optional haptic feedback if enabled in settings
            if settingsViewModel.inAppHaptics {
                triggerVibration(for: .impactOccurred)
            }

            // Save the category in case user taps undo
            redoCategory = category

            // Soft-delete the category
            category.isDeleted = true
            category.isDeletedString = DeleteRull.isDeleted.rawValue
            
            // Persist changes to the model context
//            saveContext(modelContext: modelContext)
            attemptSaveContext(context: modelContext) {  generatedAlert in
                alert = generatedAlert
            }

            // Show redo button with auto-dismissal timer
            showRedoButtonWithTimer()
        }
    }
    
    private func editieCategory(_ category: CategoryModel) {
        addVModal.editCategorie = category
        path.append(.addCategory)
       
    }

    
    /// Restores a previously deleted category if undo is triggered.
    private func undoDeleteCategory() {
        withAnimation(.spring()) {
            if let category = redoCategory {
                category.isDeleted = false
                category.isDeletedString = DeleteRull.notDeleted.rawValue
                attemptSaveContext(context: modelContext) {  generatedAlert in
                    alert = generatedAlert
                }
                redoCategory = nil
                viewState = .idle
                redoTimer?.invalidate()
            }
        }
    }
    
    /// Shows the redo button and dismisses it automatically after 5 seconds.
    private func showRedoButtonWithTimer() {
        viewState = .showRedoButton
        redoTimer?.invalidate()
        redoTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: false) { _ in
            withAnimation {
                viewState = .idle
                redoCategory = nil
            }
        }
    }
}

// MARK: - Category Cell View
/// A button styled as a colorful rounded rectangle representing a category.
fileprivate struct CategoryCellsView: View {
    let category: CategoryModel
    @Binding var path: [SectionTaskRoute]
    var enbleVibration: Bool
    var body: some View {
        Button {
            if enbleVibration {
                triggerVibration(for: .impactOccurred)
            }
            path.append(.category(category))
        } label: {
            HStack(spacing: AppConstants.Spacing.medium) {
                MainIconView(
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
            .contentShape(Rectangle()) // Expands the tap area
        }
        .buttonStyle(.plain) // Prevents default blue flash on tap
    }
}

// MARK: - Shortcut Quick Access Button
/// Reusable button for quick navigation shortcuts (Today, Reminder, etc).
fileprivate struct TaskShortcutButton: View {
    let icon: String
    let title: String
    let color: Color
    let backgroundColor: Color
    var enableVibration: Bool
    let action: () -> Void

    var body: some View {
        Button {
            if enableVibration {
                triggerVibration(for: .impactOccurred)
            }
            action()
        } label: {
            TaskButtonView(icon: icon, iconColor: color, backgroundColor: backgroundColor, title: title)
        }
        .buttonStyle(.plain)
    }
}
