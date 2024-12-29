
import SwiftUI
import SwiftData
import Lottie
import UIKit

// MARK: - DisplayBothRepeatAndReminderActivityView
/// A view to display repeated and reminder activities in a scrollable, draggable interface.
struct DisplayBothRepeatAndReminderActivityView: View {
    // MARK: - Properties
    var homeVModel: HomeViewModel
    let riminders: [ReminderDataModel]
    let routines: [RoutineDataModel]
    let currentDay: EasyStride?
    @Binding var showingInspector: Bool
    @Environment(\.modelContext) private  var modelContext: ModelContext
    
    // MARK: - Body
    var body: some View {
        ZStack {
            ScrollView {
                LazyVStack {
                    // Render Reminder Items
                    if !riminders.isEmpty {
                        ForEach(riminders) { item in
                            Reminder(
                                homeVModel: homeVModel,
                                reminder: item,
                                currentDay: currentDay,
                                showingInspector: $showingInspector, modelContext: modelContext
                            )
                        }
                    }
                    // Render Routine Items
                    if !routines.isEmpty {
                        ForEach(routines) { item in
                            Routine(
                                homeVModel: homeVModel,
                                repeated: item,
                                currentDay: currentDay,
                                showingInspector: $showingInspector, modelContext: modelContext
                            )
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

// MARK: - Reminder View
fileprivate struct Reminder: View {
    var homeVModel: HomeViewModel
    let reminder: ReminderDataModel
    let currentDay: EasyStride?
    @Binding var showingInspector: Bool
    var modelContext: ModelContext
    @State private var checkBoxSize: CGSize = .zero // Tracks the size of the CheckBoxIconView
    var body: some View {
        HStack(spacing: AppConstants.Spacing.small) {
            // Status Indicator
            StatusIndicator(color: .purple)
            // Reminder Details
            ReminderDetailsView(title: reminder.activities.name, status: reminder.status, date: reminder.date, time: reminder.time)
            // Completion Checkbox
            CheckBoxIconView(iconName: reminder.status)
                .checkBoxWithLottie(
                    status: reminder.status,
                    checkBoxSize: $checkBoxSize
                )
                .onTapGesture { toggleCompletion(for: reminder) }
        }
        .activityBackgroundWithOverlay(resolvedColor: resolvedColor, strokeColor: resolvedColor)
        
        .onTapGesture {
            homeVModel.selectedReminder = reminder
            showingInspector.toggle()
        }
    }
    
    // MARK: - Helpers
    private var resolvedColor: Color {
        Color(hex: reminder.colorHex) ?? .gray
    }
    
    private func toggleCompletion(for reminder: ReminderDataModel) {
        withAnimation {
            triggerVibration(for: .impactOccurred)
            reminder.status = (reminder.status == .complete) ? .pending : .complete
//            mainVModel.addCheckAnimation = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))
            saveContext()
        }
    }
    
    private func saveContext() {
        do {
            try modelContext.save()
            print("Context saved successfully!")
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
        }
    }
}

// MARK: - Repeated View
fileprivate struct Routine: View {
    var homeVModel: HomeViewModel
    let repeated: RoutineDataModel
    let currentDay: EasyStride?
    @Binding var showingInspector: Bool
    var modelContext: ModelContext
    @State private var checkBoxSize: CGSize = .zero // Tracks the size of the CheckBoxIconView
    var body: some View {
        HStack {
            // Status Indicator
            StatusIndicator(color: .green)
            // Routine Details
            RoutineDetailsView(title: repeated.title.name, status: repeated.status, selectedDays: repeated.selectedDays, time: repeated.time)
            
            // Completion Checkbox
            CheckBoxIconView(iconName: repeated.status)
                .checkBoxWithLottie(
                    status: repeated.status,
                    checkBoxSize: $checkBoxSize
                )
                .onTapGesture { toggleCompletion(for: repeated) }
        }.activityBackgroundWithOverlay(resolvedColor: resolvedColor, strokeColor: resolvedColor)
            .onTapGesture {
                homeVModel.selectedRoutine = repeated
                showingInspector.toggle()
            }
    }
    
    // MARK: - Helpers
    private var resolvedColor: Color {
        Color(hex: repeated.colorHex) ?? .gray
    }
    /// Toggles the completion status of a repeated activity and updates the current day accordingly.
    /// - Parameter repeated: The `RoutineDataModel` representing the repeated activity.
    private func toggleCompletion(for repeated: RoutineDataModel) {
        withAnimation {
            triggerVibration(for: .impactOccurred)
            // Toggle the status of the repeated activity
            let updatedStatus: CompletionStatus = repeated.status == .complete ? .pending : .complete
            
            updateStatus(for: repeated, to: updatedStatus)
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
    
    
    private func saveContext() {
        do {
            try modelContext.save()
            print("Context saved successfully!")
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
        }
    }
}

#Preview {
    
}
// MARK: - StatusIndicator
/// A reusable component for displaying a status indicator.
fileprivate struct StatusIndicator: View {
    let color: Color
    
    var body: some View {
        RoundedRectangle(cornerRadius: 10)
            .fill(color)
            .frame(width: 5)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white, lineWidth: 1))
    }
}
