//
//  CateroyListView.swift
//  EasyStride
//
//  Created by Zlanny on 1/18/25.
//

import SwiftUI

struct CateroyListView: View {
    let categoryList: [CategoryModel]
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(categoryList) { category in
                        CategoryCellView(category:category)
                    }
                }
                .padding(5)
            }
            .background(Color.black.opacity(0.1))
            .cornerRadius(AppConstants.Sizes.cornerRadius)
        }
    }
}

#Preview {
    CateroyListView(categoryList: [])
}
fileprivate struct CategoryCellView: View {
    let category: CategoryModel
    var body: some View {
        HStack {
            DisplayCategoryIconView(iconName: category.icon, color: getTextColor(for: resolvedColor))
            MidStringView(title: category.name.capitalized, color: getTextColor(for: resolvedColor))
                .lineLimit(1)
                .frame(maxWidth: .infinity)
        }
        .padding(AppConstants.Spacing.small)
        .frame(minWidth: 100, maxWidth: 200)
        .background(resolvedColor)
        .cornerRadius(AppConstants.Sizes.cornerRadius)
    }
    private var resolvedColor: Color {
        Color(hex: category.colorHex) ?? .gray
    }
}
