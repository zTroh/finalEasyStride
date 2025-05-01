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
    @State private var alert: AppAlert?
    var body: some View {
        VStack(alignment: .leading) {
            // MARK: Main Cell Layout
            VStack   {
                HStack(alignment: .top, spacing: AppConstants.Spacing.small) {
                    StatusIndicatorView(color: AppConstants.Colors.reminder)
                        // Reminder title + notes + time
                    CategoryReminderDetailsView(title: reminder.activityText, note: reminder.notes,endingTime: reminder.startDate, startTime: reminder.startTime, color: getTextColor(for: resolvedColor))
                    CheckBoxIconView(iconName: reminder.isComplete)
                        .frame(maxHeight: .infinity)
                        .onTapGesture {
                            if isSameDate(firstDate: reminder.startDate) {
                                toggleCompletion()
                            } else {
                                alert = AppAlert(title: "Invalid Date", message: "Cant complete task on a date that has passed or is in the future", cancelText: "Got it")
                            }
                        }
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
        .reusableAlert($alert)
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
    private func toggleCompletion() {
        withAnimation {
            triggerVibration(for: .impactOccurred)
            reminder.isComplete = (reminder.isComplete == .complete) ? .pending : .complete
            reminder.isCompleteString = reminder.isComplete == .complete ? true : false
            if reminder.isCompleteString == true {
                reminder.complationTime = Date()
            } else {
                reminder.complationTime = nil
            }
            saveContext(modelContext: modelController)
        }
    }

}
//#Preview {
//    CategoryReminderView()
//}
