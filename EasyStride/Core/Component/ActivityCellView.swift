//
//  ActivityCellView.swift
//  EasyStride
//
//  Created by Zlanny on 1/3/25.
//

import SwiftUI
import SwiftData

struct ActivityCellView: View {
    // MARK: - Properties
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    let activity: ActivityEmoji
    var modelContext: ModelContext
    var taskType: TaskType
    @State private var checkBoxSize: CGSize = .zero // Tracks the size of the CheckBoxIconView
    let currentDay: EasyStride?
    var opacity: Double = AppConstants.OpacityTests.background

    var body: some View {
        HStack {
            // Status Indicator (for non-today tasks)
            if taskType != .today {
                StatusIndicatorView(color: indicatorColor)
            }
            
            // Activity Details
            VStack(alignment: .leading) {
                MainTextView(title: activity.text, color: getTextColor(for: resolvedColor))
                    .padding(.bottom, AppConstants.Spacing.small)
                
                if taskType == .reminder {
                    // Show date and time for reminders
                    SubTextView(
                        title: getMonthAndYear(from: activity.startTime ?? Date()),
                        color: getTextColor(for: resolvedColor)
                    )
                }
                
                if taskType == .routine {
                    // Show selected days for routines
                    if let daysOfWeek = activity.daysOfWeek {
                        SubTextView(
                            title: formatSelectedDays(daysOfWeek.split(separator: ",").map { String($0) }),
                            color: getTextColor(for: resolvedColor)
                        )
                    }
                }
                
                // Completion Time
                SubTextView(
                    title: "Completed: \(getTime(from: activity.complationTime ?? Date()))",
                    color: getTextColor(for: resolvedColor)
                )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // Completion Checkbox (for non-today tasks)
            if taskType != .today {
                CheckBoxIconView(iconName: .complete)
                    .checkBoxWithLottie(status: .complete, checkBoxSize: $checkBoxSize)
            }
        }
        .activityBackgroundWithOverlay(
            resolvedColor: resolvedColor,
            strokeColor: resolvedColor,
            opacity: opacity
        )
    }

    // MARK: - Helpers
    /// Determines the appropriate color for the status indicator based on the task type.
    private var indicatorColor: Color {
        taskType == .reminder ? AppConstants.Colors.reminder : AppConstants.Colors.routine
    }

    /// Resolves the color of the activity based on its `colorHex`.
    private var resolvedColor: Color {
        Color(hex: activity.colorHex) ?? .gray
    }
}
