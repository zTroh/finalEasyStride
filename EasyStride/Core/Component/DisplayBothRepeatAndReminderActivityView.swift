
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
    var mainVModel: MainViewModel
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
                .padding()
            }
        }
        .padding(.vertical)
    }
}

// MARK: - Reminder View
fileprivate struct Reminder: View {
    var homeVModel: HomeViewModel
    let reminder: ReminderDataModel
    let currentDay: EasyStride?
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Binding var showingInspector: Bool
    var modelContext: ModelContext
    @State private var checkBoxSize: CGSize = .zero // Tracks the size of the CheckBoxIconView

    var body: some View {
        HStack(spacing: AppConstants.Spacing.small) {
            StatusIndicator(color: .purple)
            ReminderDetailsView(title: reminder.activities.name, status: reminder.status, date: reminder.date, time: reminder.time)
            CheckBoxIconView(iconName: reminder.status)
                .checkBoxWithLottie(status: reminder.status, checkBoxSize: $checkBoxSize)
                .onTapGesture {
                    toggleCompletion(for: reminder)
                }
        }
        .activityBackgroundWithOverlay(resolvedColor: resolvedColor, strokeColor: resolvedColor)
        .onTapGesture {
            triggerVibration(for: .impactOccurred)
            homeVModel.selectedReminder = reminder
            showingInspector.toggle()
        }
    }

    private var resolvedColor: Color {
        Color(hex: reminder.colorHex) ?? .gray
    }

    private func toggleCompletion(for reminder: ReminderDataModel) {
        withAnimation {
            triggerVibration(for: .impactOccurred)
            reminder.status = (reminder.status == .complete) ? .pending : .complete
            updateOrCreateCurrentDay(for: reminder)
            saveContext()
        }
    }

    private func updateOrCreateCurrentDay(for reminder: ReminderDataModel) {
        if let currentDay = currentDay {
            currentDay.status = updateCurrentDayIfNeeded(with: reminder.status)
        } else {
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
        modelContext.insert(newDay)
    }

    private func saveContext() {
        do {
            try modelContext.save()
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
        }
    }

    private func updateCurrentDayIfNeeded(with status: CompletionStatus) -> Status {
        switch status {
        case .complete:
            mainVModel.incrementLiveComplatedActivitySize()
            return mainVModel.isActivitiesCompleted() ? .checked : .neutral
        case .pending:
            mainVModel.decrementLiveComplatedActivitySize()
            return mainVModel.liveComplatedActivitySize == 0 ? .none : .neutral
        default:
            return .none
        }
    }
}


// MARK: - Repeated View
fileprivate struct Routine: View {
    var homeVModel: HomeViewModel
    let repeated: RoutineDataModel
    let currentDay: EasyStride?
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Binding var showingInspector: Bool
    var modelContext: ModelContext
    @State private var checkBoxSize: CGSize = .zero

    var body: some View {
        HStack {
            StatusIndicator(color: .green)
            RoutineDetailsView(title: repeated.title.name, status: repeated.status, selectedDays: repeated.selectedDays, time: repeated.time)
            CheckBoxIconView(iconName: repeated.status)
                .checkBoxWithLottie(status: repeated.status, checkBoxSize: $checkBoxSize)
                .onTapGesture {
                    toggleCompletion(for: repeated)
                }
        }
        .activityBackgroundWithOverlay(resolvedColor: resolvedColor, strokeColor: resolvedColor)
        .onTapGesture {
            triggerVibration(for: .impactOccurred)
            homeVModel.selectedRoutine = repeated
            showingInspector.toggle()
        }
    }

    private var resolvedColor: Color {
        Color(hex: repeated.colorHex) ?? .gray
    }

    private func toggleCompletion(for repeated: RoutineDataModel) {
        withAnimation {
            triggerVibration(for: .impactOccurred)
            repeated.status = (repeated.status == .complete) ? .pending : .complete
            updateOrCreateCurrentDay(for: repeated)
            saveContext()
        }
    }

    /// Updates the `currentDay` with the specified repeated activity.
    /// - Parameter repeated: The `RoutineDataModel` representing the repeated activity.
    private func updateOrCreateCurrentDay(for repeated: RoutineDataModel) {
        // Ensure the current day exists
        if let currentDay = currentDay {
            // Handle case when the repeated activity is marked as pending
            if repeated.status == .pending {
                // Remove the activity from the current day's activities
                currentDay.activities.removeAll { $0.id == repeated.id }
                currentDay.status = updateCurrentDayIfNeeded(with: .pending)
                
            } else {
                // Add the activity to the current day's activities if marked as complete
                let activityEmoji = ActivityEmoji(id: repeated.id, name: repeated.title.name)
                if !currentDay.activities.contains(where: { $0.id == activityEmoji.id }) {
                    currentDay.activities.append(activityEmoji)
                }
                // Update the status of the current day if needed
                currentDay.status = updateCurrentDayIfNeeded(with: .complete)
                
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
            status: updateCurrentDayIfNeeded(with: repeated.status),
            dateMarked: currentDate
        )
        if repeated.status == .complete {
            // Add the repeated activity as an `ActivityEmoji`
            let actionActivity = ActivityEmoji(id: repeated.id, name: repeated.title.name)
            newDay.activities.append(actionActivity)
        }
        // Insert the new `EasyStride` into the model context
        modelContext.insert(newDay)
    }

    private func saveContext() {
        do {
            try modelContext.save()
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
        }
    }

    private func updateCurrentDayIfNeeded(with status: CompletionStatus) -> Status {
        switch status {
        case .complete:
            mainVModel.incrementLiveComplatedActivitySize()
            return mainVModel.isActivitiesCompleted() ? .checked : .neutral
        case .pending:
            mainVModel.decrementLiveComplatedActivitySize()
            return mainVModel.liveComplatedActivitySize == 0 ? .none : .neutral
        default:
            return .none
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
          RoundedRectangle(cornerRadius: AppConstants.Sizes.cornerRadius)
              .fill(color)
              .frame(width: 3)
      }
}
