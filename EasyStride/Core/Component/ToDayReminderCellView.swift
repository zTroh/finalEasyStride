//
//  ToDayReminderCellView.swift
//  EasyStride
//
//  Created by Zlanny on 1/29/25.
//
import SwiftUI
import SwiftData

/// A view representing a single reminder task for today's date.
/// This includes task title, notes, completion checkbox, and category tags.
struct ToDayReminderCellView: View {
    // MARK: - Environment & Dependencies
    @State var settingVModel: SettingViewModel
    let activity: ActivityTaskModel
    let activities: [ActivityTaskModel]
    let currentDay: EasyStride?
    
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(\.modelContext) private var modelContext: ModelContext
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    @Environment(\.presentationMode) var presentationMode
    // MARK: - View States
    @State private var isExpanded: Bool = true
    @State private var alert: AppAlert?
    
    // MARK: - View Body
    var body: some View {
        VStack(alignment: .leading) {
            // MARK: Main Cell Layout
            VStack {
                HStack(alignment: .top, spacing: AppConstants.Spacing.small) {
                    StatusIndicatorView(color: AppConstants.Colors.reminder)
                    
                    // Reminder title + notes + time
                    ReminderDetailsView(
                        title: activity.activityText,
                        note: activity.notes,
                        status: activity.isComplete,
                        date: activity.startDate,
                        time: activity.startTime,
                        color: getTextColor(for: resolvedColor(for: activity.colorHex)),
                        lineLimit: true
                    )
                    
                    // Completion checkbox
                    CheckBoxIconView(iconName: activity.isComplete)
                        .frame(maxHeight: .infinity)
                        .onTapGesture {
							withAnimation {
								if userDefaultsDateIsToday() {
									toggleCompletion()
								} else {
									let userDefaults = UserDefaults.standard
									let currentDate = Date()
									mainVModel.fetchCurrentDayActivity(modelContext: modelContext)
									userDefaults.set(currentDate, forKey: AppConstants.UserDefault.AppStorage.currentDate)
								}
							}

                        }
                }
                
                // Category pills
                if let category = activity.category, !category.isEmpty {
                    CateroyListView(categoryList: category)
                }
            }
            
            // MARK: Expandable Notes
            if let notes = activity.notes, !notes.isEmpty, isExpanded {
                Divider()
                SubTextView(title: notes, color: getTextColor(for: resolvedColor(for: activity.colorHex)))
            }
        }
        .padding(AppConstants.Padding.small)
        .background(resolvedColor(for: activity.colorHex))
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        .onTapGesture {
            withAnimation {
                if settingVModel.inAppHaptics {
                    triggerVibration(for: .impactOccurred)
                }
                
                isExpanded.toggle()
            }
        }
        
    }
    
    // MARK: - Completion Logic
    private func toggleCompletion() {
        withAnimation {
            if settingVModel.inAppHaptics {
                triggerVibration(for: .impactOccurred)
            }
            
            
            // Toggle the completion status manually
            if activity.isComplete == .complete {
                activity.isComplete = .pending
                activity.isCompleteString = false
                activity.complationTime = nil
                if notificationsEnabled {
                    scheduleNotification(for: activity, titlle: activity.taskType ?? .routine)
                }
            } else {
                activity.isComplete = .complete
                activity.isCompleteString = true
                activity.complationTime = Date()
                UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [activity.id.uuidString])
                UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [activity.id.uuidString])
            }
            
            
            attemptSaveContext(context: modelContext) {  generatedAlert in
                alert = generatedAlert
            }
            updateOrCreateCurrentDay()
        }
    }
    
    
    private func updateOrCreateCurrentDay() {
        guard let _ = currentDay else {
            createNewCurrentDay(with: activity.isComplete)
            
            return
        }
        mainVModel.dayStatus?.status = evaluateCompletionStatus(for: activities)
        attemptSaveContext(context: modelContext) {  generatedAlert in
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
        modelContext.insert(newDay)
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }
}
