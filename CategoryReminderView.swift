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
                    CategoryReminderDetailsView(title: reminder.activityText, note: reminder.notes,endingTime: reminder.startDate, startTime: reminder.startTime, color: noteMainItemColor())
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
                resolvedColor: clearBackground(),
                strokeColor: resolvedColor,
                opacity: backgroundOpacity()
            )
            // Expanded Content
            if let notes = reminder.notes, !notes.isEmpty, isExpanded {
                SubTextView(title: notes, color: noteColor())
                    .padding()
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
            
        }
        .reusableAlert($alert)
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
