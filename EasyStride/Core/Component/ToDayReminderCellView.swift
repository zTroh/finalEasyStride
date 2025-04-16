//
//  ToDayReminderCellView.swift
//  EasyStride
//
//  Created by Zlanny on 1/29/25.
//

import SwiftUI
import SwiftData
struct ToDayReminderCellView: View {
    @State var settingVModel: SettingViewModel
    /// The activity data model being displayed.
    let activity: ActivityTaskModel
    let currentDay: EasyStride?
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(\.modelContext) private  var modelContext: ModelContext
    @State private var isExpanded: Bool = false
    @State private var checkBoxSize: CGSize = .zero // Tracks
    var body: some View {
        VStack(alignment: .leading){
        VStack {
            HStack(alignment: .top, spacing: AppConstants.Spacing.small) {
                StatusIndicatorView(color: AppConstants.Colors.reminder)
                ReminderDetailsView(title: activity.activityText, note: activity.notes, status: activity.isComplete, date: activity.startDate, time: activity.reminder?.time,color: noteMainItemColor(), lineLimit: true)
                CheckBoxIconView(iconName: activity.isComplete)
                    .frame(maxHeight: .infinity)
                    .onTapGesture {
                            toggleCompletion()
                        
                    }
            }
            if let category = activity.category, category.count > 0  {
                CateroyListView(categoryList: category)
            }
        }
        .activityBackgroundWithOverlay(resolvedColor: clearBackground(), strokeColor: resolvedColor, opacity: backgroundOpacity())
            // Expanded Content
            if let notes = activity.notes, !notes.isEmpty, isExpanded {
                SubTextView(title: notes, color: noteColor())
                    .padding()
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
    }
        .background(FullBackgroundOpacity())
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        .onTapGesture {
            withAnimation {
                
                isExpanded.toggle()
            }
        }
        
    }
    // MARK: - Helper: Set opacity based on selected navigation page
       private func FullBackgroundOpacity() -> Color {
           return  settingVModel.backgroundColor() == .dark ? resolvedColor.opacity(AppConstants.OpacityTests.background) : Color(AppConstants.Colors.notePadColor)
       }
    private func backgroundOpacity() -> Double {
        return  settingVModel.backgroundColor() == .dark ?  AppConstants.OpacityTests.background  : 9
    }
    private func noteColor() -> Color {
        settingVModel.backgroundColor() == .dark ? .white : .black

    }
    // MARK: - Helper: Set opacity based on selected navigation page
       private func clearBackground() -> Color {
           settingVModel.backgroundColor() == .dark ? Color.clear : resolvedColor
       }
 private func noteMainItemColor() -> Color {
     settingVModel.backgroundColor() == .dark ? .white : getTextColor(for: resolvedColor)
     
 }
    private var resolvedColor: Color {
        Color(hex: activity.colorHex) ?? .gray
    }

    private func toggleCompletion() {
        withAnimation {
            triggerVibration(for: .impactOccurred)
            activity.isComplete = (activity.isComplete == .complete) ? .pending : .complete
            activity.isCompleteString = activity.isComplete == .complete ? true : false
            if activity.isComplete == .complete {
                activity.complationTime = Date()
            } else {
                activity.complationTime = nil
            }
            updateOrCreateCurrentDay()
            saveContext(modelContext: modelContext)
        }
    }

    private func updateOrCreateCurrentDay() {
        guard let _ = currentDay else {
            createNewCurrentDay(with: activity.isComplete)
            return
        }
       
        if activity.isComplete == .pending {
            mainVModel.dayStatus?.status = updateCurrentDayIfNeeded(with: .pending)
        } else {
            mainVModel.dayStatus?.status = updateCurrentDayIfNeeded(with: .complete)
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
            status: updateCurrentDayIfNeeded(with: status),
            dateMarked: currentDate
        )
        // Insert the new `EasyStride` into the model context
        mainVModel.dayStatus = newDay
        modelContext.insert(newDay)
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
            // Decrement the count of completed activities
            mainVModel.incrementComplatedActivity()
            
            // If all activities are complete and there are still live activities
            if mainVModel.isActivitiesCompleted() && mainVModel.complatedActivity > 0 && mainVModel.numberOfActivity > 0 {
                return .checked
            }
            // If there are still some completed activities but not all
            else if mainVModel.complatedActivity > 0 {
                return .neutral
            }
            // No completed or live activities remaining
            return .none
            
        case .pending:
            mainVModel.decrementComplatedActivity()
            // Check if all activities are complete or there are no live activities
            if mainVModel.isActivitiesCompleted() && mainVModel.complatedActivity > 0 && mainVModel.numberOfActivity > 0 {
                return .checked
            }
            // If there are no live or completed activities
            else if mainVModel.numberOfActivity == 0 && mainVModel.complatedActivity == 0 {
                return .none
            }
            // If some activities are completed
            else if mainVModel.complatedActivity > 0 {
                return .neutral
            }
            // Default fallback
            return .none
            
        default:
            // Default to `.none` if the status doesn't match known cases
            return .none
        }
    }
}

//#Preview {
//    ToDayReminderCellView(activity: <#ActivityTaskModel#>, currentDay: <#EasyStride?#>)
//}
