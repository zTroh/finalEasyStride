//
//  CategoryRoutineView.swift
//  EasyStride
//
//  Created by Zlanny on 4/21/25.
//

import SwiftUI
import SwiftData

struct CategoryRoutineView: View {
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    @State var settingVModel: SettingViewModel
    let routine: RoutineDataModel
    let activities: [ActivityTaskModel]
    var currentActivity: ActivityTaskModel?
    let modelController: ModelContext
    @State var mainVModel: MainViewModel
    @State private var isExpanded: Bool = true
    @State private var alert: AppAlert?
    var body: some View {
        VStack(alignment: .leading) {
            // MARK: Main Cell Layout
            VStack   {
                HStack(alignment: .top, spacing: AppConstants.Spacing.small) {
                    StatusIndicatorView(color: indicatorColor(activityType: .routine))
                    // Reminder title + notes + time
                    CategoryRoutineDetailsView(title: routine.activityText, note: routine.notes, selectedDays: routine.selectedDays,endingTime: routine.endDate, color: getTextColor(for: resolvedColor(for: routine.colorHex)))
                    // Right completion checkbox
                    if userDefaultsDateIsToday() {
                        if currentActivity != nil {
                            CheckBoxIconView(iconName: currentActivity?.isComplete ?? .pending)
                                .frame(maxHeight: .infinity)
                                .onTapGesture {
                                    toggleCompletion()
                                }
                        }
                    }
                    
                }
                // Category pills
                
                if let category = routine.category, !category.isEmpty {
                    CateroyListView(categoryList: category)
                }
                
            }
            // Expanded Content
            if let notes = routine.notes, !notes.isEmpty, isExpanded {
                Divider()
                SubTextView(title: notes, color: getTextColor(for: resolvedColor(for: routine.colorHex)))
            }
        }
        .padding(AppConstants.Spacing.small)
        .background(resolvedColor(for: routine.colorHex))
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        .listRowInsets(.init(top: AppConstants.Spacing.small, leading: 16, bottom: 0, trailing: 16))
        .onTapGesture {
            withAnimation {
                if settingVModel.inAppHaptics {
                    triggerVibration(for: .impactOccurred)
                }
                isExpanded.toggle() }
        }
        
    }
}
extension CategoryRoutineView {
    private func toggleCompletion() {
        withAnimation {
            if settingVModel.inAppHaptics {
                triggerVibration(for: .impactOccurred)
            }
            currentActivity?.isComplete = (currentActivity?.isComplete == .complete) ? .pending : .complete
            currentActivity?.isCompleteString = currentActivity?.isComplete == .complete ? true : false
            if currentActivity?.isCompleteString == true {
                currentActivity?.complationTime = Date()
                if let activity = currentActivity {
                    UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [activity.id.uuidString])
                    UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [activity.id.uuidString])
                }
                
            } else {
                currentActivity?.complationTime = nil
                if let activity = currentActivity, notificationsEnabled {
                    scheduleNotification(for: activity, titlle: activity.taskType ?? .routine)
                }
            }
            attemptSaveContext(context: modelController) {  generatedAlert in
                alert = generatedAlert
            }
            updateOrCreateCurrentDay()
        }
    }
    private func updateOrCreateCurrentDay() {
        guard let _ = mainVModel.dayStatus else {
            createNewCurrentDay(with: routine.status)
            
            return
        }
        mainVModel.dayStatus?.status = evaluateCompletionStatus(for: activities)
        attemptSaveContext(context: modelController) {  generatedAlert in
            alert = generatedAlert
        }
    }
    
    /// Creates a new `EasyStride` instance for the current day with the given repeated activity.
    /// - Parameter repeated: The `RoutineDataModel` representing the repeated activity.
    private func createNewCurrentDay(with status: CompletionStatus) {
        // Get the current date
        let currentDate = Date()
        
        // Create a new `EasyStride` instance
        let newDay = EasyStride(
            date: currentDate,
            dayOfMonth: Calendar.current.component(.day, from: currentDate),
            status: evaluateCompletionStatus(for: activities),
            dateMarked: currentDate
        )
        // Insert the new `EasyStride` into the model context
        mainVModel.dayStatus = newDay
        modelController.insert(newDay)
        attemptSaveContext(context: modelController) {  generatedAlert in
            alert = generatedAlert
        }
    }
    
}

//#Preview {
//    CategoryRoutineView(settingVModel: <#SettingViewModel#>, routine: <#RoutineDataModel#>, modelController: <#ModelContext#>, mainVModel: <#MainViewModel#>)
//}
