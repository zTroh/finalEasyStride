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
    /// Position of the content area when dragged.
    @Binding var sidePosition: CGFloat
    
    // MARK: - Body
    var body: some View {
        NavigationView {
            ZStack {
                // Background color based on the selected item
                selectedItemBackground
                
                VStack(spacing: AppConstants.Spacing.small) {
                    // MARK: - Display Details for Reminder or Routine
                    
                    /// Display the details of a selected reminder if available.
                    if let reminder = homeVModel.selectedReminder {
                        detailSection(
                            content: ReminderDetailView(reminder: reminder),
                            status: reminder.status
                        )
                        Divider()
                        InspectorStatusToggleView(status: reminder.status, color: Color(AppConstants.Colors.checkStatusColor)) {
                            toggleReminderCompletion(reminder)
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
            MainTextView(title: reminder.activities.name, bigSize: true)
            VStack(alignment: .leading) {
                SubTextView(title: getMonthAndYear(from: reminder.date),bigZise: true)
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
            MainTextView(title: routine.title.name,bigSize: true)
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
                editeActivity.toggle()
            }
            
            InspectorActionButtonView(
                iconName: AppConstants.IconNames.trashCan,
                text: .delete
            ) {
                deleteActivity()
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
    private func toggleReminderCompletion(_ reminder: ReminderDataModel) {
        withAnimation {
            if reminder.status == .complete {
                let newItem = reminder
                newItem.status = .pending
            } else {
                let newItem = reminder
                newItem.status = .complete
                mainVModel.playConfitte = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))
                mainVModel.addCheckAnimation = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))
            }
            
            if currentDay == nil {
                let currentDate = Date()
                let item = EasyStride(date: currentDate, dayOfMonth: Calendar.current.component(.day, from: currentDate), status: Status.neutral, dateMarked: currentDate)
                modelContext.insert(item)
            }
            
            saveContext() // Persist the status change to the SwiftData context.
        }
    }
    
    /// Toggles the completion status of a routine.
    /// - Parameter routine: The routine whose status needs to be toggled.
    /// - Action:
    ///   - Updates the routine's status.
    ///   - Synchronizes the current day's activities based on the updated status.
    /// - Animation: Includes an animation for the toggle effect.
    private func toggleCompletion(for repeated: RoutineDataModel) {
        withAnimation {
            // Toggle the status of the repeated activity
            let updatedStatus: CompletionStatus = repeated.status == .complete ? .pending : .complete
            updateStatus(for: repeated, to: updatedStatus)
            if updatedStatus == .complete {
                mainVModel.playConfitte = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))
                mainVModel.addCheckAnimation = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))
            } else {
                mainVModel.playConfitte = .playing(.fromProgress(0, toProgress: 0, loopMode: .playOnce))
            }
            // Update the current day's activities
            updateCurrentDay(for: repeated)
            
            // Save the updated context
            saveContext()
        }
    }
    /// Updates the status of the given repeated activity.
    /// - Parameters:
    ///   - repeated: The `RoutineDataModel` to update.
    ///   - newStatus: The new `Status` to apply.
    private func updateStatus(for repeated: RoutineDataModel, to newStatus: CompletionStatus) {
        // Ensure the activity's status is updated safely
        repeated.status = newStatus
    }
    
    
    /// Updates the `currentDay` with the specified repeated activity.
    /// - Parameter repeated: The `RoutineDataModel` representing the repeated activity.
    private func updateCurrentDay(for repeated: RoutineDataModel) {
        // Ensure the current day exists
        if let currentDay = currentDay {
            // Handle case when the repeated activity is marked as pending
            if repeated.status == .pending {
                // Remove the activity from the current day's activities
                currentDay.activities.removeAll { $0.id == repeated.id }
            } else {
                // Add the activity to the current day's activities if marked as complete
                let activityEmoji = ActivityEmoji(id: repeated.id, name: repeated.title.name)
                if !currentDay.activities.contains(where: { $0.id == activityEmoji.id }) {
                    currentDay.activities.append(activityEmoji)
                }
                // Update the status of the current day if needed
                if currentDay.status == Status.none {
                    currentDay.status = .neutral
                }
            }
        } else {
            // Handle case when there is no `currentDay`
            createNewCurrentDay(with: repeated)
        }
    }
    /// Creates a new `EasyStride` instance for the current day with the given repeated activity.
    /// - Parameter repeated: The `RoutineDataModel` representing the repeated activity.
    private func createNewCurrentDay(with repeated: RoutineDataModel) {
        // Get the current date
        let currentDate = Date()
        
        // Create a new `EasyStride` instance
        let newDay = EasyStride(
            date: currentDate,
            dayOfMonth: Calendar.current.component(.day, from: currentDate),
            status: .neutral,
            dateMarked: currentDate
        )
        
        // Add the repeated activity as an `ActivityEmoji`
        let actionActivity = ActivityEmoji(id: repeated.id, name: repeated.title.name)
        newDay.activities.append(actionActivity)
        
        // Insert the new `EasyStride` into the model context
        modelContext.insert(newDay)
    }
    /// Deletes the selected activity, whether it is a reminder or routine.
    /// - Action:
    ///   - If a reminder is selected, it is deleted from the context.
    ///   - If a routine is selected, it is deleted from the context.
    /// - Note: Dismisses the presentation once the deletion is complete.
    private func deleteActivity() {
        withAnimation {
            if let reminder = homeVModel.selectedReminder {
                reminder.isDeleted = true
                if activeActivityCount == 1 {
                    sidePosition = UIScreen.main.bounds.width
                }
                
            } else if let routine = homeVModel.selectedRoutine {
                routine.isDeleted = true
                if activeActivityCount == 1 {
                    sidePosition = UIScreen.main.bounds.width
                }
            }
        }
        saveContext()
        
        presentationMode.wrappedValue.dismiss() // Dismiss the current sheet or view.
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
    HomescreenInspectorSheetView(homeVModel: HomeViewModel(), currentDay: nil, activeActivityCount: 0, sidePosition: .constant(0))
}
