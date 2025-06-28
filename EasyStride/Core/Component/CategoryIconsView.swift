//
//  CategoryIconsView.swift
//  EasyStride
//
//  Created by Zlanny on 1/12/25.
//

import SwiftUI

struct CategoryIconsView: View {
    // MARK: - Properties
    var filteredSymbols: [String]
    @Binding var image: String
    var color: Color
    var enableVibration: Bool = true
    var backgroundColor: Color
    let columns = Array(repeating:  GridItem(.flexible()), count: 4)
    var tapAction: (String) -> Void
    
    var body: some View {
        // Grid of Categories
        ScrollView {
            LazyVGrid(
                columns: columns,
                spacing: AppConstants.Spacing.large
            ) {
                ForEach(filteredSymbols, id: \.self) { item in
                    VStack {
                        MainAppIconView(
                            iconName: item,
                            color: image == item ? color : backgroundColor
                        )
                        .onTapGesture {
                            if enableVibration {
                                triggerVibration(for: .impactOccurred)
                            }
                            tapAction(item)
                        }
                    }
                }
            }
        }
    }
}


#Preview {
    CategoryIconsView(filteredSymbols: [], image: .constant(""), color: .green, enableVibration: true, backgroundColor: .red,tapAction: {_ in
        
    })
}
