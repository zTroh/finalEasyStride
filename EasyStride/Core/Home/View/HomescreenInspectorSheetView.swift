//
//  HomescreenInspectorSheetView.swift
//  EasyStride
//
//  Created by Zlanny on 12/25/24.
//

import SwiftUI
import Lottie

// MARK: - Inspector View
/// A view for displaying detailed information about selected reminders or routines.
/// - Provides options to edit or delete the selected item.
/// - Supports navigation and dynamic updates based on the selected item.

struct HomescreenInspectorSheetView: View {
    // MARK: - Properties
    
    /// ViewModel for managing the state and logic of the home view.
    var homeVModel: HomeViewModel
    
    /// Represents the current day information.
    let currentDay: EasyStride?
    let activeActivityCount: Int
    /// Environment property for dismissing the current presentation.
    @Environment(\.presentationMode) var presentationMode
    
    /// SwiftData context for saving or modifying data.
    @Environment(\.modelContext) private var modelContext
    @Environment(MainViewModel.self)  var mainVModel: MainViewModel
    /// Tracks whether the edit activity sheet is being presented.
    @State private var editeActivity = false
    @State private var showActionSheet = false

    // MARK: - Body
    var body: some View {
        NavigationView {
            ZStack {
                // Background color based on the selected item
                selectedItemBackground
                
                VStack(spacing: AppConstants.Spacing.medium) {
                    // MARK: - Display Details for Reminder or Routine
                    
                    /// Display the details of a selected reminder if available.
                    if let reminder = homeVModel.selectedReminder {
                        detailSection(
                            content: ReminderDetailView(reminder: reminder),
                            status: reminder.status
                        )
                        Divider()
                        InspectorStatusToggleView(status: reminder.status, color: Color(AppConstants.Colors.checkStatusColor)) {
                            toggleCompletion(for: reminder)
                        }
                    }
                    
                    /// Display the details of a selected routine if available.
                    if let routine = homeVModel.selectedRoutine {
                        detailSection(
                            content: RoutineDetailView(routine: routine),
                            status: routine.status
                        )
                        Divider()
                        InspectorStatusToggleView(status: routine.status, color: Color(AppConstants.Colors.checkStatusColor)) {
                            toggleCompletion(for: routine)
                        }
                        
                    }
                    // MARK: - Action Buttons
                    /// Displays buttons for editing or deleting the selected item.
                    actionButtons
                }
                .padding(.horizontal)
                .navigationBarTitleDisplayMode(.inline)
                .navigationTitle(
                    homeVModel.selectedReminder != nil ? "Reminder Details" : "Routine Details"
                )
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        SubNavigationCloseButtonView(presentationMode: presentationMode)
                    }
                }
                .sheet(isPresented: $editeActivity) {
                    RoutinedActivityView()
                }
                LottieView(animation: .named("Confetti.json"))
                    .configure { lottieView in
                        lottieView.contentMode = .scaleToFill
                    }
                    .playbackMode(mainVModel.playConfitte)
                    .animationDidFinish { _ in
                        mainVModel.playConfitte = .paused
                    }
                    .allowsHitTesting(false)
            }
            .actionSheet(isPresented: $showActionSheet) {
                ActionSheet(title: Text(homeVModel.selectedReminder != nil ? " \(AppConstants.AlertUtility.deleteTask) reminder?": " \(AppConstants.AlertUtility.deleteTask)  routine?"),
                            buttons: [
                                .cancel(),
                                .destructive(
                                    Text(homeVModel.selectedReminder != nil ? "Delete Reminder" : "Delete Routine"),
                                    action: {
                                        withAnimation {
                                            triggerVibration(for: .impactOccurred)
                                            deleteActivity()
                                        }
                                    }
                                )
                            ]
                )
            }
        }
    }
}
// MARK: - Reminder Detail View
/// Displays detailed information about a reminder.
fileprivate struct ReminderDetailView: View {
    /// The reminder to display details for.
    let reminder: ReminderDataModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
            MainTextView(title: reminder.text, bigSize: true)
            VStack(alignment: .leading) {
                SubTextView(title: getMonthAndYear(from: reminder.startDate),bigZise: true)
                if let time = reminder.time {
                    SubTextView(title: getTime(from: time),bigZise: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Routine Detail View
/// Displays detailed information about a routine.
fileprivate struct RoutineDetailView: View {
    /// The routine to display details for.
    let routine: RoutineDataModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
            MainTextView(title: routine.text,bigSize: true)
            SubTextView(
                title: formatSelectedDays(routine.selectedDays.split(separator: ",").map { String($0) }),
                bigZise: true)
            if let time = routine.time  {
                SubTextView(title: getMonthAndYear(from: time),bigZise: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Subviews
extension HomescreenInspectorSheetView {
    /// A reusable section for displaying details of a reminder or routine.
    /// - Parameters:
    ///   - content: The detailed view to display.
    ///   - status: The completion status of the item.
    ///   - onStatusChange: Action to perform when the status is toggled.
    private func detailSection(
        content: some View,
        status: CompletionStatus
    ) -> some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.medium) {
            content
        }
    }
    
    /// Displays buttons for editing or deleting the selected activity.
    private var actionButtons: some View {
        HStack(spacing: AppConstants.Spacing.medium) {
            InspectorActionButtonView(
                iconName: AppConstants.IconNames.edit,
                text: .edit
            ) {
                triggerVibration(for: .impactOccurred)
                editeActivity.toggle()
            }
            
            InspectorActionButtonView(
                iconName: AppConstants.IconNames.trashCan,
                text: .delete
            ) {
                triggerVibration(for: .impactOccurred)
                showActionSheet.toggle()
            }
        }
    }
    
    // MARK: - Subviews
    /// Background color based on the selected reminder or routine
    private var selectedItemBackground: some View {
        Group {
            if let reminder = homeVModel.selectedReminder {
                Color(hex: reminder.colorHex)?.opacity(0.2)
            } else if let routine = homeVModel.selectedRoutine {
                Color(hex: routine.colorHex)?.opacity(0.2)
            } else {
                Color.clear
            }
        }
        .ignoresSafeArea() // Ensures the background fills the entire screen
    }
}

// MARK: - Helpers
extension HomescreenInspectorSheetView {
    
    /// Toggles the completion status of a reminder.
    /// - Parameter reminder: The reminder whose status needs to be toggled.
    /// - Action:
    ///   - If the current status is `.complete`, it is changed to `.pending`.
    ///   - If the current status is `.pending`, it is changed to `.complete`.
    /// - Animation: Includes an animation for the toggle effect.
    private func toggleCompletion(for reminder: ReminderDataModel) {
        withAnimation {
            triggerVibration(for: .impactOccurred)
            reminder.status = (reminder.status == .complete) ? .pending : .complete
            mainVModel.playConfitte = .playing(.fromProgress(0, toProgress: reminder.status == .complete ? 1 : 0, loopMode: reminder.status == .complete ? .playOnce : .autoReverse))
            updateOrCreateCurrentDay(for: reminder)
            saveContext()
        }
    }
    
    private func updateOrCreateCurrentDay(for reminder: ReminderDataModel) {
        // Ensure the current day exists
        if let currentDay = currentDay {
            // Handle case when the repeated activity is marked as pending
            if reminder.status == .pending {
                // Remove the activity from the current day's activities
                currentDay.activities.removeAll { $0.id == reminder.id }
                currentDay.status = updateCurrentDayIfNeeded(with: .pending)
                
            } else {
                // Add the activity to the current day's activities if marked as complete
                let activityEmoji = ActivityEmoji(id: reminder.id, name: reminder.text, isSelected: false, colorHex: reminder.colorHex, startTime: reminder.startDate, complationTime: Date(), taskType: .reminder)
                if !currentDay.activities.contains(where: { $0.id == activityEmoji.id }) {
                    currentDay.activities.append(activityEmoji)
                }
                // Update the status of the current day if needed
                currentDay.status = updateCurrentDayIfNeeded(with: .complete)
                
            }
        } else {
            // Handle case when there is no `currentDay`
            createNewCurrentDay(with: reminder)
        }
    }
    private func createNewCurrentDay(with reminder: ReminderDataModel) {
        let currentDate = Date()
        let newDay = EasyStride(
            date: currentDate,
            dayOfMonth: Calendar.current.component(.day, from: currentDate),
            status: updateCurrentDayIfNeeded(with: reminder.status),
            dateMarked: currentDate
        )
        if reminder.status == .complete {
            // Add the routine activity as an `ActivityEmoji`

            let actionActivity = ActivityEmoji(id: reminder.id, name: reminder.text, isSelected: false, colorHex: reminder.colorHex, startTime: reminder.startDate, complationTime: Date(), taskType: .reminder)
            newDay.activities.append(actionActivity)
        }
        modelContext.insert(newDay)
    }
    
    /// Toggles the completion status of a routine.
    /// - Parameter routine: The routine whose status needs to be toggled.
    /// - Action:
    ///   - Updates the routine's status.
    ///   - Synchronizes the current day's activities based on the updated status.
    /// - Animation: Includes an animation for the toggle effect.
    private func toggleCompletion(for repeated: RoutineDataModel) {
        withAnimation {
            triggerVibration(for: .impactOccurred)
            repeated.status = (repeated.status == .complete) ? .pending : .complete
            mainVModel.playConfitte = .playing(.fromProgress(0, toProgress:  repeated.status == .complete ? 1 : 0, loopMode:  repeated.status == .complete ? .playOnce : .autoReverse))
                       
            updateOrCreateCurrentDay(for: repeated)
            saveContext()
        }
    }

    /// Updates the status of the current day based on the completion status of an activity.
    /// - Parameter status: The completion status of the activity, either `.complete`, `.pending`, or other.
    /// - Returns: The updated `Status` for the current day:
    ///   - `.checked`: All activities are complete.
    ///   - `.neutral`: Some activities are complete, but not all.
    ///   - `.none`: No activities are completed.
    private func updateCurrentDayIfNeeded(with status: CompletionStatus) -> Status {
        switch status {
        case .complete:
            // Increment the count of completed activities
            mainVModel.incrementLiveComplatedActivitySize()
            
            // Return `.checked` if all activities are complete, otherwise `.neutral`
            return mainVModel.isActivitiesCompleted() ? .checked : .neutral

        case .pending:
            // Decrement the count of completed activities
            mainVModel.decrementLiveComplatedActivitySize()
            
            // Return `.none` if no activities are completed, otherwise `.neutral`
            return mainVModel.liveComplatedActivitySize == 0 ? .none : .neutral

        default:
            // Default to `.none` for unhandled statuses
            return .none
        }
    }

    /// Updates the status of the current day after an activity deletion.
    /// - Parameter status: The completion status of the activity being deleted.
    /// - Returns: The updated `Status` for the current day:
    ///   - `.checked`: All activities are complete.
    ///   - `.neutral`: Some activities are complete, but not all.
    ///   - `.none`: No activities remain or all are pending.
    private func updateCurrentDayIfNeededForDeletion(with status: CompletionStatus) -> Status {
        // Decrement the total number of live activities
        mainVModel.decrementLiveActivitySize()
        
        switch status {
        case .complete:
            // Decrement the count of completed activities
            mainVModel.decrementLiveComplatedActivitySize()
            
            // If all activities are complete and there are still live activities
            if mainVModel.isActivitiesCompleted() && mainVModel.liveComplatedActivitySize > 0 && mainVModel.liveActivitySize > 0 {
                return .checked
            }
            // If there are still some completed activities but not all
            else if mainVModel.liveComplatedActivitySize > 0 {
                return .neutral
            }
            // No completed or live activities remaining
            return .none
            
        case .pending:
            // Check if all activities are complete or there are no live activities
            if mainVModel.isActivitiesCompleted() && mainVModel.liveComplatedActivitySize > 0 && mainVModel.liveActivitySize > 0 {
                return .checked
            }
            // If there are no live or completed activities
            else if mainVModel.liveActivitySize == 0 && mainVModel.liveComplatedActivitySize == 0 {
                return .none
            }
            // If some activities are completed
            else if mainVModel.liveComplatedActivitySize > 0 {
                return .neutral
            }
            // Default fallback
            return .none
            
        default:
            // Default to `.none` if the status doesn't match known cases
            return .none
        }
    }
 
    
    
    /// Updates the `currentDay` with the specified repeated activity.
    /// - Parameter repeated: The `RoutineDataModel` representing the repeated activity.
    private func updateOrCreateCurrentDay(for routine: RoutineDataModel) {
        // Ensure the current day exists
        if let currentDay = currentDay {
            // Handle case when the repeated activity is marked as pending
            if routine.status == .pending {
                // Remove the activity from the current day's activities
                currentDay.activities.removeAll { $0.id == routine.id }
                currentDay.status = updateCurrentDayIfNeeded(with: .pending)
                
            } else {
                // Add the activity to the current day's activities if marked as complete
                let activityEmoji = ActivityEmoji(id: routine.id, name: routine.text, isSelected: false, colorHex: routine.colorHex, startTime: routine.startDate, complationTime: Date(), daysOfWeek: routine.selectedDays, taskType: .routine)
                if !currentDay.activities.contains(where: { $0.id == activityEmoji.id }) {
                    currentDay.activities.append(activityEmoji)
                }
                // Update the status of the current day if needed
                currentDay.status = updateCurrentDayIfNeeded(with: .complete)
                
            }
        } else {
            // Handle case when there is no `currentDay`
            createNewCurrentDay(with: routine)
        }
    }
    /// Creates a new `EasyStride` instance for the current day with the given repeated activity.
    /// - Parameter repeated: The `RoutineDataModel` representing the repeated activity.
    private func createNewCurrentDay(with routine: RoutineDataModel) {
        // Get the current date
        let currentDate = Date()
        
        // Create a new `EasyStride` instance
        let newDay = EasyStride(
            date: currentDate,
            dayOfMonth: Calendar.current.component(.day, from: currentDate),
            status: updateCurrentDayIfNeeded(with: routine.status),
            dateMarked: currentDate
        )
        if routine.status == .complete {
            // Add the repeated activity as an `ActivityEmoji`
            let actionActivity = ActivityEmoji(id: routine.id, name: routine.text, isSelected: false, colorHex: routine.colorHex, startTime: routine.startDate, complationTime: Date(), daysOfWeek: routine.selectedDays, taskType: .routine)
            newDay.activities.append(actionActivity)
        }
        // Insert the new `EasyStride` into the model context
        modelContext.insert(newDay)
    }
    /// Deletes the selected activity, whether it is a reminder or routine.
    /// - Action:
    ///   - If a reminder is selected, it marks the reminder as deleted and updates the current day's status.
    ///   - If a routine is selected, it marks the routine as deleted, updates the current day's status,
    ///     and removes the routine's associated activities from the current day.
    /// - Note: Saves the context after deletion and dismisses the presentation.
    private func deleteActivity() {
        withAnimation {
            // Handle the deletion of a selected reminder
            if let reminder = homeVModel.selectedReminder {
                reminder.isDeleted = true // Mark the reminder as deleted
                
                // Check if there is a current day entry
                if let currentDay = currentDay {
                    // Update the day's status after deletion
                    currentDay.status = updateCurrentDayIfNeededForDeletion(with: reminder.status)
                    // Remove the activity associated with the deleted routine from the current day
                    currentDay.activities.removeAll { $0.id == reminder.id }
                } else {
                    // Create a new day entry if none exists
                    createNewCurrentDay(with: reminder)
                }
                
            // Handle the deletion of a selected routine
            } else if let routine = homeVModel.selectedRoutine {
                routine.isDeleted = true // Mark the routine as deleted
                
                // Check if there is a current day entry
                if let currentDay = currentDay {
                    // Update the day's status after deletion
                    currentDay.status = updateCurrentDayIfNeededForDeletion(with: routine.status)
                    // Remove the activity associated with the deleted routine from the current day
                    currentDay.activities.removeAll { $0.id == routine.id }
                } else {
                    // Create a new day entry if none exists
                    createNewCurrentDay(with: routine)
                }
            }
        }
        
        // Save changes to the data context
        saveContext()
        
        // Dismiss the current sheet or view after deletion
        presentationMode.wrappedValue.dismiss()
    }

    
    /// Saves changes to the SwiftData context.
    /// - Action:
    ///   - Attempts to persist changes made to the data model.
    /// - Error Handling:
    ///   - Prints an error message if the save operation fails.
    private func saveContext() {
        do {
            try modelContext.save() // Save the changes.
            print("Context saved successfully!") // Log success message.
        } catch {
            print("Failed to save context: \(error.localizedDescription)") // Log error details.
        }
    }
}
/// Enumeration representing the types of actions available in the `InspectorView`.
/// - `edit`: Represents an edit action.
/// - `delete`: Represents a delete action.
enum IntrospectionActionButton: String {
    case edit   /// Action for editing an item.
    case delete /// Action for deleting an item.
}


#Preview {
    HomescreenInspectorSheetView(homeVModel: HomeViewModel(), currentDay: nil, activeActivityCount: 0)
}
