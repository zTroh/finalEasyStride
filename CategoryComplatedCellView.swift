//
//  CategoryComplatedCellView.swift
//  EasyStride
//
//  Created by Zlanny on 4/21/25.
//

import SwiftUI
import SwiftData

struct CategoryComplatedCellView: View {
    @State var settingVModel: SettingViewModel
    let activity: ActivityTaskModel
    @State private var isExpanded: Bool = false
    var body: some View {
        VStack(alignment: .leading) {
            VStack(alignment: .leading) {
                MainTextView(title: activity.activityText,color: getTextColor(for: resolvedColor))
                    .lineLimit(nil)
                // Category list if available
                if let category = activity.category, !category.isEmpty {
                    CateroyListView(categoryList: category)
                }
            }
            .activityBackgroundWithOverlay(
                resolvedColor: resolvedColor,
                strokeColor: resolvedColor,
                opacity: 9)
            // Expanded notes
            if let notes = activity.notes, !notes.isEmpty, isExpanded {
                SubTextView(title: notes, color: textColor())
                    .padding()
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .background(Color(AppConstants.Colors.notePadColor))
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        .onTapGesture {
            withAnimation { isExpanded.toggle() }
        }
    }
}
extension CategoryComplatedCellView {
    /// Returns the resolved main activity color.
    private var resolvedColor: Color {
        Color(hex: activity.colorHex) ?? .gray
    }
    /// Color for subtext and labels.
    private func textColor() -> Color {
        settingVModel.backgroundColor() == .dark ? .white : getTextColor(for: resolvedColor)
    }
}

//#Preview {
//    CategoryComplatedCellView()
//}
