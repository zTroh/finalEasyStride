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
    let reminder: ActivityTaskModel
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
                    CategoryReminderDetailsView(title: reminder.activityText, note: reminder.notes,endingTime: reminder.startDate, color: getTextColor(for: resolvedColor))
                }
                // Category pills
                if let category = reminder.category, !category.isEmpty {
                    CateroyListView(categoryList: category)
                }
                
            }.activityBackgroundWithOverlay(
                resolvedColor: resolvedColor,
                strokeColor: resolvedColor,
                opacity: 9
            )
            
        }
        .background(Color(AppConstants.Colors.notePadColor))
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

}
//#Preview {
//    CategoryReminderView()
//}
