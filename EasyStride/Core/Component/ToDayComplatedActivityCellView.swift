//
//  ActivityCellView.swift
//  EasyStride
//
//  Created by Zlanny on 1/3/25.
//

import SwiftUI
import SwiftData

/// A reusable view that represents a completed activity (reminder or routine) for today.
/// Provides details like title, time, notes, category, and allows unchecking (marking as pending).
struct ToDayComplatedActivityCellView: View {
    // MARK: - Environment & State
    @State var settingVModel: SettingViewModel
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    let activity: ActivityTaskModel
    let activities: [ActivityTaskModel]
    var modelContext: ModelContext
    @Binding var presentationMode: PresentationMode
    @State private var isExpanded: Bool = true
    @State private var checkBoxSize: CGSize = .zero
    @State private var alert: AppAlert?
    // MARK: - View Body
    var body: some View {
        VStack(alignment: .leading) {
            VStack(alignment: .leading) {
                HStack(alignment: .top) {
                    // Left status indicator (only for reminders/routines)
                    if activity.taskType != .today {
                        StatusIndicatorView(color: indicatorColor)
                    }
                    
                    // Main details column
                    VStack(alignment: .leading) {
                        VStack(alignment: .leading, spacing: 0) {
                            MainTextView(
                                title: activity.activityText,
                                color: getTextColor(for: resolvedColor(for: activity.colorHex))
                            )
                            if let notes = activity.notes, !notes.isEmpty {
                                SmallImageView(iconName: AppConstants.IconNames.textAppend, color: getTextColor(for: resolvedColor(for: activity.colorHex)))
                            }
                        }
                        .padding(.bottom, AppConstants.Spacing.small)
                        
                        // Subtext: Dates and Days
                        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
                            if activity.taskType == .reminder {
                                SubTextView(
                                    title: "Ending: Today - \(getMonthAndYear(from: activity.startDate))",
                                    color: getTextColor(for: resolvedColor(for: activity.colorHex))
                                )
                            }
                            
                            if activity.taskType == .routine, let daysOfWeek = activity.daysOfWeek {
                                SubTextView(
                                    title: sortedAndFormattedSelectedDays(daysOfWeek),
                                    color: getTextColor(for: resolvedColor(for: activity.colorHex))
                                )
                            }
                            
                            if let endDate = activity.endDate {
                                SubTextView(
                                    title: "Ending: \(dayOfWeek(from: activity.startDate)) - \(getMonthAndYear(from: endDate))",
                                    color: getTextColor(for: resolvedColor(for: activity.colorHex))
                                )
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    // Right completion checkbox
                    if activity.taskType != .today {
                        CheckBoxIconView(iconName: .complete)
                            .frame(maxHeight: .infinity)
                            .onTapGesture {
                                if userDefaultsDateIsToday(){
                                    toggleCompletion()
                                } else {
                                    $presentationMode.wrappedValue.dismiss()
                                }
                            }
                    }
                }
                
                // Category list if available
                if let category = activity.category, !category.isEmpty {
                    CateroyListView(categoryList: category)
                }
            }
            
            // Expanded notes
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
    
    // MARK: - Actions
    
    /// Toggles activity completion back to pending and updates status model.
    private func toggleCompletion() {
        withAnimation {
            if settingVModel.inAppHaptics {
                triggerVibration(for: .impactOccurred)
            }
            
            activity.isComplete = .pending
            activity.isCompleteString = false
            activity.complationTime = nil
            
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [activity.id.uuidString])
            UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [activity.id.uuidString])
            
            
            attemptSaveContext(context: modelContext) {  generatedAlert in
                alert = generatedAlert
            }
            updateOrCreateCurrentDay()
        }
    }
    private func updateOrCreateCurrentDay() {
        guard let _ = mainVModel.dayStatus else {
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
    
    // MARK: - UI Helpers

    /// Returns status color based on task type.
    private var indicatorColor: Color {
        switch activity.taskType {
            case .reminder: return AppConstants.Colors.reminder
            case .routine: return AppConstants.Colors.routine
            default: return .clear
        }
    }
}
