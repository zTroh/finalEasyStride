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
    let currentDay: EasyStride?
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(\.modelContext) private  var modelContext: ModelContext
    @State private var isExpanded: Bool = false
    @State private var checkBoxSize: CGSize = .zero
    let date: Date?
    var body: some View {
        VStack(alignment: .leading){
            VStack {
                HStack(alignment: .top, spacing: AppConstants.Spacing.small) {
                    StatusIndicatorView(color: .green)
                    RoutineDetailsView(title: activity.activityText, note: activity.notes, status: activity.isComplete, selectedDays: activity.daysOfWeek ?? "", time: activity.routine?.time, endDate: activity.endDate, lineLimit: true, color:  noteMainItemColor())
                    conditionalCheckBox(for: activity, on: date)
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
            .cornerRadius(AppConstants.Sizes.cornerRadius)
            // Expanded Content
            if let notes = activity.notes, !notes.isEmpty, isExpanded {
                SubTextView(title: notes, color: noteColor())
                    .padding()
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .background( FullBackgroundOpacity())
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
            if activity.isCompleteString == true {
                activity.complationTime = Date()
            } else {
                activity.complationTime = nil
            }
            saveContext(modelContext: modelContext)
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
                        
                        if isSameDate(firstDate: date) {
                            withAnimation {
                                toggleCompletion()
                            }
                        }
                    }
            } else {
                // 🔹 No specific date provided — fallback to base logic
                CheckBoxIconView(iconName: activity.isComplete)
                    .onTapGesture {
                        guard isCurrentWeekDay(weeks: activity.daysOfWeek ?? "") else { return }
                        
                        withAnimation {
                            toggleCompletion()
                        }
                    }
            }
        }
    }
    
}

