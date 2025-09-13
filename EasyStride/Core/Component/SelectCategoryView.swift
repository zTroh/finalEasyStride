//
//  SelectCategoryView.swift
//  EasyStride
//
//  Created by Zlanny on 1/12/25.
//

import SwiftUI
import SwiftData

// MARK: - Main View to Select Categories
struct SelectCategoryView: View {
    @Environment(\.modelContext) private var modelContext: ModelContext
    var settingVModel: SettingViewModel
    @Bindable var addVModal: AddActivityModelView
    @Binding var path: [TaskFlowRoute]
    var enableVibration: Bool = true
    // Fetched categories via SwiftData
    @Query(filter: CategoryModel.returnAllCategories()) private var categories: [CategoryModel] 
    // Tracks the last selected category for scroll focus
    @State private var lastSelectedSymbol: UUID?

    var color: Color
    
    var body: some View {
        
            VStack(spacing: AppConstants.Spacing.medium) {
                
                // Show selected categories in horizontal scroll
                if !addVModal.allSeletedCategories.isEmpty {
                    ScrollViewReader { proxy in
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: AppConstants.Spacing.small) {
                                ForEach(addVModal.allSeletedCategories, id: \.self) { category in
                                    SelectedCategoryView(category: category) {
                                        if enableVibration {
                                            triggerVibration(for: .impactOccurred)
                                        }
                                        addVModal.allSeletedCategories.removeAll { $0.id == category.id }
                                    }
                                    .id(category.id)
                                }
                            }
                            .padding(AppConstants.Spacing.small)
                        }
                        .background(Color.black.opacity(0.1))
                        .cornerRadius(AppConstants.Sizes.cornerRadius)
                        .onChange(of: lastSelectedSymbol) { newID, _ in
                            if let id = newID {
                                withAnimation {
                                    proxy.scrollTo(id, anchor: .center)
                                }
                            }
                        }
                    }
                }
                
                // Grid of category icons (or empty state)
                GroupBox {
                    CategorysIconView(
                        color: settingVModel.selectedAccentColor,
                        addVModal: addVModal,
                        categories: categories,
                        enableVibration: enableVibration,
                        lastSelectedSymbol: $lastSelectedSymbol,
                        path: $path,
                        modelContext: modelContext
                    )
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        path.append(.createNewCategory)
                    } label: {
                        
                        SubHeaderTextView(title: "Create", color: getTextColor(for: settingVModel.selectedAccentColor))
                    }
					.applyButtonStyle(tint: settingVModel.selectedAccentColor)

                }

            }
            .padding()
            .navigationTitle("Select Categories")
            .customNavigationBarColor(titleColor: UIColor(settingVModel.selectedAccentColor))
        
    }
}

// MARK: - Selected Category Tag
struct SelectedCategoryView: View {
    let category: CategoryModel
    let onRemove: () -> Void

    var body: some View {
        HStack {
            DisplayCategoryIconView(iconName: category.icon, color: getTextColor(for: Color(hex: category.colorHex) ?? .gray))
            DefaultTextView(title: category.name.capitalized, color: getTextColor(for: Color(hex: category.colorHex) ?? .gray))
                .frame(maxWidth: .infinity)
            Button(action: onRemove) {
                DisplayCategoryIconView(iconName: AppConstants.IconNames.plus, color: getTextColor(for: Color(hex: category.colorHex) ?? .gray))
                    .rotationEffect(.degrees(45)) // Rotated plus = remove
            }
        }
        .padding(AppConstants.Spacing.small)
        .frame(minWidth: 100, maxWidth: 200)
        .background(Color(hex: category.colorHex))
        .cornerRadius(AppConstants.Sizes.cornerRadius)
    }
}

private struct CreateNewCategoryButton: View {
    @Binding var path: [TaskFlowRoute]
    var color: Color = .gray
    var enableVibration: Bool = true
    var body: some View {
        Button {
            withAnimation {
                if enableVibration {
                    triggerVibration(for: .impactOccurred)
                }
                path.append(.createNewCategory)
            }
        } label: {
            VStack(spacing: AppConstants.Spacing.small) {
                MainAppIconView(iconName: AppConstants.IconNames.pluscircle, color: getTextColor(for: color))
                DefaultTextView(title: "Create new category", color: getTextColor(for: color))
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(color)
        
    }
}


// MARK: - Category Icon Grid
struct CategorysIconView: View {
    var color: Color
    @Bindable var addVModal: AddActivityModelView
    var categories: [CategoryModel]
    var enableVibration: Bool = true
    @Binding var lastSelectedSymbol: UUID?
    @Binding var path: [TaskFlowRoute]
    var modelContext: ModelContext
    @State private var alert: AppAlert?
    
    let columns = Array(repeating: GridItem(.flexible(), spacing: AppConstants.Spacing.medium), count: 3)

    var body: some View {
        if !categories.isEmpty {
            ScrollView {
                LazyVGrid(columns: columns, spacing: AppConstants.Spacing.small) {
                    ForEach(categories, id: \.self) { category in
                        Button {
                            withAnimation {
                                if enableVibration {
                                    triggerVibration(for: .impactOccurred)
                                }
                                toggleSelection(for: category)
                                lastSelectedSymbol = category.id
                            }
                        } label: {
                            VStack(spacing: AppConstants.Spacing.small) {
                                MainAppIconView(iconName: category.icon, color: getTextColor(for: Color(hex: category.colorHex) ?? .gray))
                                DefaultTextView(title: category.name, color: getTextColor(for: Color(hex: category.colorHex) ?? .gray))
                                    .lineLimit(1)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: category.colorHex))
                        .overlay(
                            RoundedRectangle(cornerRadius: AppConstants.Sizes.cornerRadius)
                                .stroke(
                                    addVModal.allSeletedCategories.contains(category)
                                    ? Color.white.opacity(0.3)
                                    : Color.clear,
                                    lineWidth: AppConstants.Sizes.cornerRadius
                                )
                        )
                        .cornerRadius(AppConstants.Sizes.cornerRadius)
                        .contextMenu {
                            // Edit Category
                            Button {
                                addVModal.editCategorie = category
                                path.append(.createNewCategory)
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }

                            // Delete Category
                            Button(role: .destructive) {
                                withAnimation {
                                    deleteSelectedCategories(for: category)
                                }
                            } label: {
                                Label("Delete", systemImage: AppConstants.IconNames.trashCan)
                            }
                        }
                    }
                    CreateNewCategoryButton(path: $path, color: color, enableVibration: enableVibration)
                        .cornerRadius(AppConstants.Sizes.cornerRadius)
                }
            }

        } else {
            // Empty state fallback
            ContentUnavailableView(
                "No category found",
                systemImage: AppConstants.IconNames.taskIncomplatedTask,
                description: Text("Tap here to create a new category")
            )
            .onTapGesture {
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                path.append(.createNewCategory)
            }
        }
    }

    /// Toggle category selection for add/edit task
    private func toggleSelection(for category: CategoryModel) {
        if addVModal.allSeletedCategories.contains(category) {
            addVModal.allSeletedCategories.removeAll { $0.id == category.id }
        } else {
            addVModal.allSeletedCategories.append(category)
        }
    }

    /// Remove category from task and delete from storage
    private func deleteSelectedCategories(for category: CategoryModel) {
        addVModal.allSeletedCategories.removeAll { $0.id == category.id }
        modelContext.delete(category)
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }
}

