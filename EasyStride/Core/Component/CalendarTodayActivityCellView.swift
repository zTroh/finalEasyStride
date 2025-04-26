//
//  CalendarTodayActivityItemView.swift
//  EasyStride
//
//  Created by Zlanny on 4/13/25.
//

import SwiftUI
import SwiftData

struct CalendarTodayActivityCellView: View {
    let activity: ActivityTaskModel
    let currentDay: EasyStride?
    let navPage: CalendarNavigationPage
    @State var mainVModel: MainViewModel
    @State var settingVModel: SettingViewModel
    @Environment(\.modelContext) private  var modelContext: ModelContext
    @State private var isExpanded: Bool = false
    var body: some View {
        VStack(alignment: .leading){
        VStack {
            HStack(spacing: AppConstants.Spacing.small) {
                    StatusIndicatorView(color: activity.taskType == .reminder ? AppConstants.Colors.reminder : AppConstants.Colors.routine)
                
                CalendarActivityDetailView(title:activity.activityText, note: activity.notes, status: activity.isComplete, time: activity.isComplete == .complete ? activity.complationTime : activity.startTime, dayWeek: activity.startTime,color: noteMainItemColor(for: navPage))
                    CheckBoxIconView(iconName: activity.isComplete)
                        .onTapGesture {
                                if isSameDate(firstDate: activity.startDate) {
                                    toggleCompletion()
                            }
                        }
                
            }
            if let category = activity.category, category.count > 0  {
                CateroyListView(categoryList: category)
            }
        }
        .activityBackgroundWithOverlay(resolvedColor: clearBackground(for: navPage), strokeColor: resolvedColor, opacity: backgroundOpacity(for: navPage))
            // Expanded Content
            if let notes = activity.notes, !notes.isEmpty, isExpanded {
                SubTextView(title: notes, color: noteColor(for: navPage))
                    .padding()
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
    }
        .background(FullBackgroundOpacity(for: navPage))
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        .onTapGesture {
            withAnimation {
                isExpanded.toggle()
            }
        }
        
    }
    // MARK: - Helper: Set opacity based on selected navigation page
       private func backgroundOpacity(for page: CalendarNavigationPage) -> Double {
           switch page {
           case .week: return settingVModel.backgroundColor() == .dark ?  AppConstants.OpacityTests.background  : 9
           case .month: return 9    // Softer in month view
           }
       }
    
    
    // MARK: - Helper: Set opacity based on selected navigation page
       private func FullBackgroundOpacity(for page: CalendarNavigationPage) -> Color {
           switch page {
           case .week: return settingVModel.backgroundColor() == .dark ? resolvedColor.opacity(AppConstants.OpacityTests.background) : Color(AppConstants.Colors.notePadColor)
           case .month: return  Color(AppConstants.Colors.notePadColor)    // Softer in month view
           }
       }
    // MARK: - Helper: Set opacity based on selected navigation page
       private func clearBackground(for page: CalendarNavigationPage) -> Color {
           switch page {
           case .week: return settingVModel.backgroundColor() == .dark ? Color.clear : resolvedColor
           case .month: return  resolvedColor    // Softer in month view
           }
       }

       private func noteColor(for page: CalendarNavigationPage) -> Color {
           switch page {
           case .week: return settingVModel.backgroundColor() == .dark ? .white : .black
           case .month: return  .black   // Softer in month view
           }
       }
    private func noteMainItemColor(for page: CalendarNavigationPage) -> Color {
        switch page {
        case .week: return settingVModel.backgroundColor() == .dark ? .white : getTextColor(for: resolvedColor)
        case .month: return  getTextColor(for: resolvedColor)   // Softer in month view
        }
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
            status: Status.none,
            dateMarked: currentDate
        )
        // Insert the new `EasyStride` into the model context
        mainVModel.dayStatus = newDay
        modelContext.insert(newDay)
    }
    
}

//#Preview {
//    CalendarTodayActivityItemView()
//}
