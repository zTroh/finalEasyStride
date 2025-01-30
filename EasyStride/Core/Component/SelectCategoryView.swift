//
//  SelectCategoryView.swift
//  EasyStride
//
//  Created by Zlanny on 1/12/25.
//

import SwiftUI
import SwiftData

struct SelectCategoryView: View {
    // State to track selected symbols
    @Bindable var addVModal:AddActivityModelView
    @Query var categories: [CategoryModel]
    @State private var lastSelectedSymbol: UUID? // Tracks the last selected symbol for scrolling
        
    var body: some View {
        VStack(spacing: AppConstants.Spacing.medium) {
            if !addVModal.allSeletedCategories.isEmpty {
                         // Horizontal ScrollView with ScrollViewReader for selected symbols
                         ScrollViewReader { proxy in
                             ScrollView(.horizontal, showsIndicators: false) {
                                 HStack(spacing: 12) {
                                     ForEach(addVModal.allSeletedCategories, id: \.self) { category in
                                         SelectedCategoryView(category:category) {
                                             triggerVibration(for: .impactOccurred)
                                             addVModal.allSeletedCategories.removeAll { $0.id == category.id }
                                         }
                                         .id(category.id) // Assign unique IDs for scrolling
                                     }
                                 }
                                 .padding(AppConstants.Spacing.small)
                             }
                             .background(Color.black.opacity(0.1))
                             .cornerRadius(AppConstants.Sizes.cornerRadius)
                             .onChange(of: lastSelectedSymbol) { newSymbol, oldSymbol in
                                 // Scroll to the last selected symbol when it changes
                                 if let symbol = newSymbol {
                                     withAnimation {
                                         proxy.scrollTo(symbol, anchor: .center)
                                     }
                                 }
                             }
                         }
                     }
            GroupBox {
                CategorysIconView(categories: categories, allSeletedCategories: $addVModal.allSeletedCategories, lastSelectedSymbol: $lastSelectedSymbol)
            }
        }
        .padding()
        .navigationTitle("Select Categories")
    }
    
}
struct SelectedCategoryView: View {
    let category: CategoryModel
    let onRemove: () -> Void
    
    var body: some View {
        HStack {
            DisplayCategoryIconView(iconName: category.icon,color: getTextColor(for: Color(category.colorHex)))
            MidStringView(title: category.name.capitalized,color: getTextColor(for: Color(category.colorHex)))
                .frame(maxWidth: .infinity)
            Button(action: onRemove) {
                DisplayCategoryIconView(iconName: AppConstants.IconNames.plus,color: getTextColor(for: Color(category.colorHex)))
                    .rotationEffect(.degrees(45))
            }
        }
        .padding(AppConstants.Spacing.small)
        .frame(minWidth: 100, maxWidth: 200)
        .background(Color(hex: category.colorHex))
        .cornerRadius(AppConstants.Sizes.cornerRadius)
    }
}

struct CategorysIconView: View {
    var categories: [CategoryModel]
    @Binding var allSeletedCategories: [CategoryModel]
    @Binding var lastSelectedSymbol: UUID?
    let columns = Array(repeating:  GridItem(.flexible(), spacing: AppConstants.Spacing.medium), count: 3)
    var body: some View {
        // Grid of Categories
        if !categories.isEmpty {
            ScrollView {
                LazyVGrid(columns:columns, spacing: AppConstants.Spacing.medium) {
                    ForEach(categories, id: \.self) { categorie in
                        Button(action: {
                            withAnimation {
                                triggerVibration(for: .impactOccurred)
                                toggleSelection(for: categorie)
                                lastSelectedSymbol = categorie.id
                            }
                        }) {
                            VStack(spacing: AppConstants.Spacing.small) {
                                HeaderIconView(iconName: categorie.icon)
                                MidStringView(title: categorie.name)
                                    .lineLimit(1)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: categorie.colorHex))
                        .overlay(
                            RoundedRectangle(cornerRadius: AppConstants.Sizes.cornerRadius)
                                .stroke(allSeletedCategories.contains(categorie) ? Color.white.opacity(0.3) : Color.clear, lineWidth: AppConstants.Sizes.cornerRadius)
                        )
                        .cornerRadius(AppConstants.Sizes.cornerRadius)
                    }
                }
            }
        } else {
            ContentUnavailableView("No category found",
                                   systemImage: AppConstants.IconNames.taskIncomplatedTask,
                                   description: Text("head backwards and click on the plus (+) button to add a new category")
            )
        }
    }
    // Function to toggle selection
    private func toggleSelection(for categoryModel: CategoryModel) {
        if allSeletedCategories.contains(categoryModel) {
            allSeletedCategories.removeAll { $0.id == categoryModel.id }
        } else {
            allSeletedCategories.append(categoryModel)
        }
    }
}

//#Preview {
//    SelectCategoryView()
//}
