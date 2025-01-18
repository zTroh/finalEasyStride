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
                        CategoryCell(category:category)
                    }
                }
                .padding(5)
            }
            .background(Color.black.opacity(0.1))
            .cornerRadius(AppConstants.Sizes.cornerRadius)
        }
    }
}

fileprivate struct CategoryCell: View {
    let category: CategoryModel
    var body: some View {
        HStack {
            DisplayCategoryIconView(iconName: category.icon, color: getTextColor(for: Color(category.colorHex)))
            MidStringView(title: category.name.capitalized, color: getTextColor(for: Color(category.colorHex)))
                .lineLimit(1)
                .frame(maxWidth: .infinity)
        }
        .padding(AppConstants.Spacing.small)
        .frame(minWidth: 100, maxWidth: 200)
        .background(Color(hex: category.colorHex))
        .cornerRadius(AppConstants.Sizes.cornerRadius)
    }
}

#Preview {
    CateroyListView(categoryList: [])
}
