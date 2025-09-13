//
//  CategoryCellView.swift
//  EasyStride
//
//  Created by Zlanny on 4/13/25.
//

import SwiftUI

struct CategoryCellView: View {
    let category: CategoryModel
    var body: some View {
        HStack {
            DisplayCategoryIconView(iconName: category.icon, color: getTextColor(for: resolvedColor))
            DefaultTextView(title: category.name.capitalized, color: getTextColor(for: resolvedColor))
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

//#Preview {
//    CategoryCellView()
//}
