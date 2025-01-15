//
//  SelectCategoryView.swift
//  EasyStride
//
//  Created by Zlanny on 1/12/25.
//

import SwiftUI

struct SelectCategoryView: View {
    // State to track selected symbols
    @Binding var selectedSymbols: Set<String>
    @State private var lastSelectedSymbol: String? // Tracks the last selected symbol for scrolling
        
    var body: some View {
        VStack(spacing: AppConstants.Spacing.medium) {
            if !selectedSymbols.isEmpty {
                         // Horizontal ScrollView with ScrollViewReader for selected symbols
                         ScrollViewReader { proxy in
                             ScrollView(.horizontal, showsIndicators: false) {
                                 HStack(spacing: 12) {
                                     ForEach(selectedSymbols.sorted(), id: \.self) { symbol in
                                         SelectedCategoryView(symbol: symbol, categoryName: symbol) {
                                             selectedSymbols.remove(symbol)
                                         }
                                         .id(symbol) // Assign unique IDs for scrolling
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
                CategorysIconView(filteredSymbols: AppConstants.IconNames.sfSymbols, selectedSymbols: $selectedSymbols, lastSelectedSymbol: $lastSelectedSymbol)
            }
        }
        .padding()
        .navigationTitle("Select Categories")
    }
    
}
struct SelectedCategoryView: View {
    let symbol: String
    let categoryName: String
    let onRemove: () -> Void
    
    var body: some View {
        HStack {
            SettingSectionIconView(iconName:symbol)
            MidStringView(title: categoryName.capitalized)
                .frame(maxWidth: .infinity)
            Button(action: onRemove) {
                SettingSectionIconView(iconName:AppConstants.IconNames.plus)
                    .rotationEffect(.degrees(45))
            }
        }
        .padding(AppConstants.Spacing.small)
        .frame(minWidth: 150, maxWidth: 200)
        .background(Color.blue)
        .cornerRadius(AppConstants.Sizes.cornerRadius)
    }
}

struct CategorysIconView: View {
    var filteredSymbols: [String]
    @Binding var selectedSymbols: Set<String>
    @Binding var lastSelectedSymbol: String?
    let columns = Array(repeating:  GridItem(.flexible(), spacing: AppConstants.Spacing.medium), count: 3)
    var body: some View {
        // Grid of Categories
        ScrollView {
            LazyVGrid(columns:columns, spacing: AppConstants.Spacing.medium) {
                ForEach(filteredSymbols, id: \.self) { item in
                    Button(action: {
                        withAnimation {
                            toggleSelection(for: item)
                            lastSelectedSymbol = item
                        }
                    }) {
                        VStack(spacing: AppConstants.Spacing.medium) {
                            HeaderIconView(iconName: item)
                            MidStringView(title: item)
                                .lineLimit(1)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.random.opacity(0.3))
                    .overlay(
                        RoundedRectangle(cornerRadius: AppConstants.Sizes.cornerRadius)
                            .stroke(selectedSymbols.contains(item) ? Color.white.opacity(0.3) : Color.clear, lineWidth: AppConstants.Sizes.cornerRadius)
                    )
                    .cornerRadius(AppConstants.Sizes.cornerRadius)
                }
            }
        }
    }
    // Function to toggle selection
    private func toggleSelection(for symbol: String) {
        if selectedSymbols.contains(symbol) {
            selectedSymbols.remove(symbol)
        } else {
            selectedSymbols.insert(symbol)
        }
    }
}

//#Preview {
//    SelectCategoryView()
//}
