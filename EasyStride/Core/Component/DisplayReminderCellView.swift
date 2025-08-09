//
//  DisplayReminderCellView.swift
//  EasyStride
//
//  Created by Zlanny on 1/17/25.
//

import SwiftUI
import SwiftData

struct DisplayReminderCellView: View {
    /// The activity data model being displayed.
    let activity: ActivityTaskModel
    let currentDay: EasyStride?
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(\.modelContext) private  var modelContext: ModelContext
    @State private var checkBoxSize: CGSize = .zero // Tracks the size of the CheckBoxIconView
    @State private var alert: AppAlert?
    let opacity: Bool
    var body: some View {
        
        VStack {
        HStack(spacing: AppConstants.Spacing.small) {
            StatusIndicatorView(color: AppConstants.Colors.reminder)
            DisplayTodayActivityDetailView(
                title: activity.activityText,
                note: activity.notes,
                status: activity.isComplete,
                date: activity.startTime,
                time: activity.isComplete == .complete ? activity.complationTime : activity.startTime,
                color: opacity ? .white : getTextColor(for: resolvedColor),
                activityStrikethrough: false
            )
            CheckBoxIconView(iconName: activity.isComplete)
                .onTapGesture {
                    toggleCompletion()
                }
        }
    }
        .activityBackgroundWithOverlay(resolvedColor: resolvedColor, strokeColor: resolvedColor, opacity: opacity ? AppConstants.OpacityTests.background : 9)
        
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
            }else {
                activity.complationTime = nil
            }
            attemptSaveContext(context: modelContext) {  generatedAlert in
                alert = generatedAlert
            }
        }
    }


}
