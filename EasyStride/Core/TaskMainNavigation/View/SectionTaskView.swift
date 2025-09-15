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
enum SheetType: Identifiable {
    case todayTask, reminderTask, routinesTask, categoriedTask(CategoryModel), deletedTask, createCategory
    
    var id: Int {
        switch self {
            case .todayTask:
                return 1
            case .reminderTask:
                return 2
            case .routinesTask:
                return 3
            case .categoriedTask:
                return 4
            case .deletedTask:
                return 5
            case .createCategory:
                return 6
        }
    }
}

// MARK: - SectionTaskView
/// The main view displaying quick access shortcuts and a list of categories.
struct SectionTaskView: View {
    // MARK: - AppStorage
    @AppStorage(AppConstants.UserDefault.AppStorage.notificationsEnabled) var notificationsEnabled: Bool = true
    
    // MARK: - Environment Objects
    @Environment(MainViewModel.self) private var mainVModel
    @Environment(HistoryViewModel.self) private var historyVModel
    @Environment(SettingViewModel.self) private var settingsViewModel
    @Environment(\.modelContext) private var modelContext: ModelContext
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.presentationMode) var presentationMode
    
    /// Fetches EasyStride models for today only (used for background data reference)
    @Query(filter: EasyStride.currentPredicate()) private var currentDay: [EasyStride]
    @Query(filter: CategoryModel.returnAllCategories()) private var categories: [CategoryModel] // Fetches all categories
    @Query(filter: ActivityTaskModel.allCurrentActivityiesWithSpontaneous()) private var activities: [ActivityTaskModel]
    
    // MARK: - State
    @State private var addVModal: AddActivityModelView = .init()
    @State private var path: [SectionTaskRoute] = [] // Navigation stack path
    @State private var redoCategory: CategoryModel? // Temporarily holds a deleted category for undo
    @State private var redoTimer: Timer? // Timer to auto-dismiss redo option
    @State private var viewState: TodayTasksViewState = .idle // View state for redo UI
    @State private var alert: AppAlert?
    
    @State private var activeSheet: SheetType?
    @Namespace private var glassNamespace
    
    private let gridItems = Array(repeating: GridItem(.flexible(), spacing: AppConstants.Spacing.medium), count: 2)
    
    // MARK: - Body
    var body: some View {
        ZStack(alignment: .bottom) {
			if settingsViewModel.changeBackgroundColorOnSwipe {
				Color(settingsViewModel.backgroundColorf)
					.ignoresSafeArea()
			} else {
				if shouldShowDarkBackground {
					BackgroundColor()
				}
			}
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
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            // Floating Redo Button at bottom
            RedoButtonView(settingVModel: settingsViewModel, colorScheme: colorScheme, viewState: $viewState, timer: $redoTimer) {
                undoDeleteCategory()
            }
        }
        .sheet(item: $activeSheet, onDismiss: {
        }, content: { sheetType in
			if #available(iOS 26.0, *) {
                switch sheetType {
                    case .todayTask:
                        TodayTasksView(mainVModel: mainVModel, settingVModel: settingsViewModel, historyVModel: historyVModel, colorScheme: colorScheme, modelContext: modelContext)
                            .navigationTransition(.zoom(sourceID: "TodayGlassNamespace", in: glassNamespace))
                    case .reminderTask:
                        ReminderView(mainVModel: mainVModel, settingVModel: settingsViewModel, historyVModel: historyVModel, currentDay: currentDay.first, colorScheme: colorScheme, modelContext: modelContext, notificationsEnabled: notificationsEnabled)
                            .navigationTransition(.zoom(sourceID: "ReminderGlassNamespace", in: glassNamespace))
                    case .routinesTask:
                        RoutinedActivityView(mainVModel: mainVModel, settingVModel: settingsViewModel, historyVModel: historyVModel,currentDay: currentDay.first, colorScheme: colorScheme, modelContext: modelContext, notificationsEnabled: notificationsEnabled)
                            .navigationTransition(.zoom(sourceID: "RoutineGlassNamespace", in: glassNamespace))
                    case .deletedTask:
                        DeletedTasksView(mainVModel: mainVModel, settingVModel: settingsViewModel, historyVModel: historyVModel, colorScheme: colorScheme, modelContext: modelContext, notificationsEnabled: notificationsEnabled, activities: activities)
                            .navigationTransition(.zoom(sourceID: "DeleteGlassNamespace", in: glassNamespace))
                    case .categoriedTask(let categoryModel):
                        CategoriesMainView(mainVModel: mainVModel, settingVModel: settingsViewModel, historyVModel: historyVModel, category: categoryModel,currentDay: currentDay.first,  colorScheme: colorScheme, modelContext: modelContext, notificationsEnabled: notificationsEnabled)
                            .matchedTransitionSource(id: "categoriedTaskGlassNamespace", in: glassNamespace)
                    case .createCategory:
                        NavigationStack {
                            SFCategorySelectionView(addVModal: addVModal, modelContext: modelContext, showExitButton: true)
                            
                            
                        }
                        .presentationDetents([.medium])
                        .navigationTransition(.zoom(sourceID: "CategoriesGlassNamespace", in: glassNamespace))
                }
            } else {
                switch sheetType {
                    case .todayTask:
                        TodayTasksView(mainVModel: mainVModel, settingVModel: settingsViewModel, historyVModel: historyVModel, colorScheme: colorScheme, modelContext: modelContext)
                    case .reminderTask:
                        ReminderView(mainVModel: mainVModel, settingVModel: settingsViewModel, historyVModel: historyVModel, currentDay: currentDay.first, colorScheme: colorScheme, modelContext: modelContext, notificationsEnabled: notificationsEnabled)
                    case .routinesTask:
                        RoutinedActivityView(mainVModel: mainVModel, settingVModel: settingsViewModel, historyVModel: historyVModel,currentDay: currentDay.first, colorScheme: colorScheme, modelContext: modelContext, notificationsEnabled: notificationsEnabled)
                    case .deletedTask:
                        DeletedTasksView(mainVModel: mainVModel, settingVModel: settingsViewModel, historyVModel: historyVModel, colorScheme: colorScheme, modelContext: modelContext, notificationsEnabled: notificationsEnabled, activities: activities)
                    case .categoriedTask(let categoryModel):
                        CategoriesMainView(mainVModel: mainVModel, settingVModel: settingsViewModel, historyVModel: historyVModel, category: categoryModel,currentDay: currentDay.first,  colorScheme: colorScheme, modelContext: modelContext, notificationsEnabled: notificationsEnabled)
                    case .createCategory:
                        NavigationStack {
                            SFCategorySelectionView(addVModal: addVModal, modelContext: modelContext, showExitButton: true)
                                
                            
                        }
                        .presentationDetents([.medium])
                       
                }
            }
        })
        
    }
}

// MARK: - Quick Access Section (Today / Reminder / Routine / Deleted)
extension SectionTaskView {
    private var quickAccessSection: some View {
        Section {
            LazyVGrid(columns: gridItems, spacing: AppConstants.Spacing.medium) {
                TaskShortcutButton(icon: AppConstants.IconNames.star, title: "Today", color: .yellow, backgroundColor: .yellow, enableVibration: settingsViewModel.inAppHaptics, glassNamespace: glassNamespace) {
                    activeSheet = .todayTask
                }
                
                TaskShortcutButton(icon: AppConstants.IconNames.calendar, title: "Reminder", color: .purple, backgroundColor: AppConstants.Colors.reminder, enableVibration: settingsViewModel.inAppHaptics,  glassNamespace: glassNamespace) {
                    activeSheet = .reminderTask
                }
                TaskShortcutButton(icon: AppConstants.IconNames.clipboard, title: "Routine", color: .green, backgroundColor: AppConstants.Colors.routine, enableVibration: settingsViewModel.inAppHaptics, glassNamespace: glassNamespace) {
                    activeSheet = .routinesTask
                }
                TaskShortcutButton(icon: AppConstants.IconNames.trashCan, title: "Delete", color: .red, backgroundColor: .red, enableVibration: settingsViewModel.inAppHaptics, glassNamespace: glassNamespace) {
                    activeSheet = .deletedTask
                }
            }
        }
    }
}

// MARK: - Dynamic Categories Section
extension SectionTaskView {
    private var categoriesSection: some View {
        Section(
            header:
                HStack {
                    HeaderTextView(title: "Categories", bold: true)
                    Spacer()
                    
					if #available(iOS 26.0, *) {
                        Button {
                            activeSheet = .createCategory
                        } label: {
                            HeaderIconGradientView(iconName: AppConstants.IconNames.pluscircle)
                                .matchedTransitionSource(id: "CategoriesGlassNamespace", in: glassNamespace)
                        }
                        
                        .modifier(
                            GlassEffectIfAvailableModifier(
                                color: settingsViewModel.selectedAccentColor)
                        )
                        
                    } else {
                        Button {
                            activeSheet = .createCategory
                        } label: {
                            HeaderIconGradientView(iconName: AppConstants.IconNames.pluscircle)
                        }
                        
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
							if #available(iOS 26.0, *) {
                                CategoryCellsView(
                                    category: category,
                                    activeSheet: $activeSheet,
                                    enbleVibration: settingsViewModel.inAppHaptics, glassNamespace: glassNamespace
                                )
                                .padding(.bottom, AppConstants.Spacing.small)

                                .cateogrySwipeActions(
                                    category: category,
                                    settingVModel: settingsViewModel,
                                    deleteAction: { category in deleteCategory(
                                        category
                                    )
                                    },
                                    editAction: {
                                        category in editieCategory(category)
                                    })
                                
                                .listRowBackground(Color.clear)
                            } else {
                                CategoryCellsView(
                                    category: category,
                                    activeSheet: $activeSheet,
                                    enbleVibration: settingsViewModel.inAppHaptics, glassNamespace: glassNamespace
                                )
                                .padding(.bottom, AppConstants.Spacing.small)
                                .cateogrySwipeActions(
                                    category: category,
                                    settingVModel: settingsViewModel,
                                    deleteAction: { category in deleteCategory(
                                        category
                                    )
                                    },
                                    editAction: {
                                        category in editieCategory(category)
                                    })
                                .listRowBackground(Color.clear)
                            }
                            
                        }
                    }
                }
                .listRowSeparator(.hidden)
                .listRowInsets(.init(top: AppConstants.Spacing.small, leading: 16, bottom: 0, trailing: 16))
    }
}

// MARK: - Redo Logic for Undoing Category Deletion
extension SectionTaskView {
	/// Logic:
	/// - If the user selected the "System" theme in settings:
	/// → Use the device's current color scheme to decide (dark mode = true).
	/// - If the user selected a specific theme manually:
	/// → Use the computed theme color and check if it's dark.
	var shouldShowDarkBackground: Bool {
		if settingsViewModel.selectedBackgroundColor == .system {
			return colorScheme == .dark
		} else {
			return settingsViewModel.backgroundColor() == .dark
		}
	}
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
    @Binding var activeSheet: SheetType?
    var enbleVibration: Bool
    var glassNamespace: Namespace.ID
    var body: some View {
        
		if #available(iOS 26.0, *) {
            Button {
                if enbleVibration {
                    triggerVibration(for: .impactOccurred)
                }
                activeSheet = .categoriedTask(category)
            } label: {
                HStack(spacing: AppConstants.Spacing.medium) {
                    MainIconView(
                        iconName: category.icon,
                        color: getTextColor(
                            for: resolvedColor(for: category.colorHex)
                        )
                    )
					SubTextView( title: category.name, color: getTextColor(
						for: Color(hex: category.colorHex) ?? .white
  ))
                    Spacer()
                    Image(systemName: AppConstants.IconNames.chevronRight)
                        .foregroundStyle(
                            getTextColor(
                                for: resolvedColor(for: category.colorHex))
                        )
                }
                .padding(AppConstants.Padding.medium)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassEffect(
                    .regular.tint(Color(hex: category.colorHex) ?? .gray),
                    in: RoundedRectangle(
                        cornerRadius: AppConstants.Sizes.cornerRadius
                    )
                )
                .contentShape(Rectangle()) // Expands the tap area
                .matchedTransitionSource(
                    id: "categoriedTaskGlassNamespace",
                    in: glassNamespace
                )
                
            }
            .buttonStyle(.plain) // Prevents default blue flash on tap
        } else {
            Button {
                if enbleVibration {
                    triggerVibration(for: .impactOccurred)
                }
                activeSheet = .categoriedTask(category)
            } label: {
                HStack(spacing: AppConstants.Spacing.medium) {
                    MainIconView(
                        iconName: category.icon,
                        color: getTextColor(
                            for: Color(hex: category.colorHex) ?? .white
                        )
                    )
					SubTextView( title: category.name, color: getTextColor(
						for: Color(hex: category.colorHex) ?? .white
  ))

                    Spacer()
                    Image(systemName: AppConstants.IconNames.chevronRight)
                        .foregroundStyle(
                            getTextColor(
                                for: Color(hex: category.colorHex) ?? .white
                            )
                        )
                }
                .padding(AppConstants.Padding.medium)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(hex: category.colorHex) ?? .gray)
                .cornerRadius(AppConstants.Sizes.cornerRadius)
                .contentShape(Rectangle()) // Expands the tap area
                
                
            }
            .buttonStyle(.plain) // Prevents default blue flash on tap
        }
        
        
        
        
        
        
        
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
    var glassNamespace: Namespace.ID
    let action: () -> Void
    
    var body: some View {
		if #available(iOS 26.0, *) {
            Button {
                if enableVibration {
                    triggerVibration(for: .impactOccurred)
                }
                action()
            } label: {
                TaskButtonView(icon: icon, iconColor: color, backgroundColor: backgroundColor, title: title)
            }
            .buttonStyle(.plain)
            .glassEffect(
                .regular.tint(backgroundColor),
                in: RoundedRectangle(
                    cornerRadius: AppConstants.Sizes.cornerRadius
                )
            )
            .matchedTransitionSource(id: "\(title)GlassNamespace", in: glassNamespace)
        } else {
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
}

