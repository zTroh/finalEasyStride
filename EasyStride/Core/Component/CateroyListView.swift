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
