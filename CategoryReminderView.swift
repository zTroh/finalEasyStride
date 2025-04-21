//
//  CategoryReminderView.swift
//  EasyStride
//
//  Created by Zlanny on 4/21/25.
//

import SwiftUI
import SwiftData
struct CategoryReminderView: View {
    @State var settingVModel: SettingViewModel
    let reminder: ReminderDataModel
    let modelController: ModelContext
    @State var mainVModel: MainViewModel
    @State private var isExpanded: Bool = false
    
    var body: some View {
        VStack(alignment: .leading) {
            // MARK: Main Cell Layout
            VStack   {
                HStack(alignment: .top, spacing: AppConstants.Spacing.small) {
                    StatusIndicatorView(color: AppConstants.Colors.reminder)
                        // Reminder title + notes + time
                    CategoryReminderDetailsView(title: reminder.activityText, note: reminder.notes, endingTime: reminder.startDate)
                }
                // Category pills
                if let category = reminder.category, !category.isEmpty {
                    CateroyListView(categoryList: category)
                }
                
            }.activityBackgroundWithOverlay(
                resolvedColor: clearBackground(),
                strokeColor: resolvedColor,
                opacity: backgroundOpacity()
            )
            
        }
        .background(fullBackgroundOpacity())
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        .onTapGesture {
            withAnimation { isExpanded.toggle() }
        }

    }
}
extension CategoryReminderView {
    private var resolvedColor: Color {
        Color(hex: reminder.colorHex) ?? .gray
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
//    CategoryReminderView()
//}
