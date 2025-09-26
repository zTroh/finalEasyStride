//
//  TodayRoutineCellView.swift
//  EasyStride
//
//  Created by Zlanny on 1/29/25.
//

import SwiftUI
import SwiftData

struct TodayRoutineCellView: View {
    @State var settingVModel: SettingViewModel
    let activity: ActivityTaskModel
    let activities: [ActivityTaskModel]
    let currentDay: EasyStride?
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(\.modelContext) private  var modelContext: ModelContext
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    @Environment(\.presentationMode) var presentationMode
    @State private var isExpanded: Bool = true
    @State private var checkBoxSize: CGSize = .zero
    @State private var alert: AppAlert?
    
    let date: Date?
    var body: some View {
        VStack(alignment: .leading){
            VStack {
                HStack(alignment: .top, spacing: AppConstants.Spacing.small) {
                    StatusIndicatorView(
                        color:indicatorColor(activityType: .routine)
                    )
                    RoutineDetailsView(title: activity.activityText, note: activity.notes, status: activity.isComplete, selectedDays: activity.daysOfWeek ?? "", time: activity.routine?.time, endDate: activity.endDate, lineLimit: true, color:  getTextColor(for: resolvedColor(for: activity.colorHex)))
                    conditionalCheckBox(for: activity, on: date)
                        .frame(maxHeight: .infinity)
                }
                if let category = activity.category, category.count > 0  {
                    CateroyListView(categoryList: category)
                }
            }
            .cornerRadius(AppConstants.Sizes.cornerRadius)
            // Expanded Content
            if let notes = activity.notes, !notes.isEmpty, isExpanded {
                Divider()
                SubTextView(title: notes, color: getTextColor(for: resolvedColor(for: activity.colorHex)))
            }
        }
        .padding(AppConstants.Spacing.small)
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
    
    private func toggleCompletion() {
        withAnimation {
            if settingVModel.inAppHaptics {
                triggerVibration(for: .impactOccurred)
            }
            activity.isComplete = (activity.isComplete == .complete) ? .pending : .complete
            activity.isCompleteString = activity.isComplete == .complete ? true : false
            if activity.isCompleteString == true {
                activity.complationTime = Date()
            } else {
                activity.complationTime = nil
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
    // MARK: - Conditional Completion Toggle View
    @ViewBuilder
    private func conditionalCheckBox(for activity: ActivityTaskModel, on date: Date?) -> some View {
        // Only proceed if the activity has an end date
        if activity.endDate != nil {
            if let date = date {
                // 🔹 Show .pending if the date is in the future, else show actual completion status
                CheckBoxIconView(iconName: date > Date() ? .pending : activity.isComplete)
                    .onTapGesture {
                        guard isCurrentWeekDay(weeks: activity.daysOfWeek ?? "") else { return }
                        
						withAnimation {
                        if isSameDate(firstDate: date) {
                                if userDefaultsDateIsToday() {
                                    toggleCompletion()
                                } else {
									let userDefaults = UserDefaults.standard
									let currentDate = Date()
									mainVModel.fetchCurrentDayActivity(modelContext: modelContext)
									userDefaults.set(currentDate, forKey: AppConstants.UserDefault.AppStorage.currentDate)
                                }

                        } else {
							let userDefaults = UserDefaults.standard
							let currentDate = Date()
							mainVModel.fetchCurrentDayActivity(modelContext: modelContext)
							userDefaults.set(currentDate, forKey: AppConstants.UserDefault.AppStorage.currentDate)
                        }
                    }
					}
            } else {
                // 🔹 No specific date provided — fallback to base logic
                CheckBoxIconView(iconName: activity.isComplete)
                    .onTapGesture {
                        guard isCurrentWeekDay(weeks: activity.daysOfWeek ?? "") else { return }
                        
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
        }
    }
    
}

