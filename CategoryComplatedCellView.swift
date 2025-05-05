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
                MainTextView(title: activity.activityText,color: noteMainItemColor())
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lineLimit(nil)
                // Category list if available
                if let category = activity.category, !category.isEmpty {
                    CateroyListView(categoryList: category)
                }
            }
            .activityBackgroundWithOverlay(
                resolvedColor: clearBackground(),
                strokeColor: resolvedColor,
                opacity: backgroundOpacity())
            // Expanded notes
            if let notes = activity.notes, !notes.isEmpty, isExpanded {
                SubTextView(title: notes, color: noteColor())
                    .padding()
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        
        .background(fullBackgroundOpacity())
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
    // MARK: - Background Logic
    private func fullBackgroundOpacity() -> Color {
        settingVModel.backgroundColor() == .dark
            ? resolvedColor.opacity(AppConstants.OpacityTests.background)
            : Color(AppConstants.Colors.notePadColor)
    }

    private func backgroundOpacity() -> Double {
        settingVModel.backgroundColor() == .dark ? AppConstants.OpacityTests.background : 9
    }

    private func clearBackground() -> Color {
        settingVModel.backgroundColor() == .dark ? Color.clear : resolvedColor
    }

    private func noteColor() -> Color {
        settingVModel.backgroundColor() == .dark ? .white : .black
    }

    private func noteMainItemColor() -> Color {
        settingVModel.backgroundColor() == .dark ? .white : getTextColor(for: resolvedColor)
    }
}

//#Preview {
//    CategoryComplatedCellView()
//}
