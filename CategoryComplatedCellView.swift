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
                MainTextView(title: activity.activityText, color: textColor())
                    .lineLimit(nil)
                // Category list if available
                if let category = activity.category, !category.isEmpty {
                    CateroyListView(categoryList: category)
                }
            }
            .activityBackgroundWithOverlay(
                resolvedColor: clearOverlayBackground(),
                strokeColor: resolvedColor,
                opacity: backgroundOpacity())
            // Expanded notes
            if let notes = activity.notes, !notes.isEmpty, isExpanded {
                SubTextView(title: notes, color: textColor())
                    .padding()
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .background(containerBackgroundColor())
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

    /// Chooses the correct background container color.
    private func containerBackgroundColor() -> Color {
        settingVModel.backgroundColor() == .dark
            ? resolvedColor.opacity(AppConstants.OpacityTests.background)
            : Color(AppConstants.Colors.notePadColor)
    }

    /// Calculates background overlay opacity.
    private func backgroundOpacity() -> Double {
        settingVModel.backgroundColor() == .dark
            ? AppConstants.OpacityTests.background
            : 9
    }

    /// Background overlay fallback color.
    private func clearOverlayBackground() -> Color {
        settingVModel.backgroundColor() == .dark ? .clear : resolvedColor
    }
    /// Color for subtext and labels.
    private func textColor() -> Color {
        settingVModel.backgroundColor() == .dark ? .white : getTextColor(for: resolvedColor)
    }
}

//#Preview {
//    CategoryComplatedCellView()
//}
