//
//  CateroyListView.swift
//  EasyStride
//
//  Created by Zlanny on 1/18/25.
//

import SwiftUI

struct CateroyListView: View {
    let categoryList: [CategoryModel]

    // Only show non-deleted categories
    var categories: [CategoryModel] {
        categoryList.filter { $0.isDeletedString == DeleteRull.notDeleted.rawValue }
    }

    var body: some View {
        // If no categories, just show an empty space
        if categories.isEmpty {
            EmptyView()
        } else {
            // Otherwise, show the horizontal list
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(categories) { category in
                            CategoryCellView(category: category)
                        }
                    }
                    .padding(5)
                }
                .background(Color.black.opacity(0.1))
                .cornerRadius(AppConstants.Sizes.cornerRadius)
            }
        }
    }
}

#Preview {
    CateroyListView(categoryList: [])
}
