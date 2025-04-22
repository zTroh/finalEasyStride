//
//  TaskTypePickerView.swift
//  EasyStride
//
//  Created by Zlanny on 1/4/25.
//

import SwiftUI

/// Segmented picker view for selecting a task type, with optional filtering and automatic fallback.
struct TaskTypePickerView: View {
    @Binding var selectedTaskType: TaskType
    var visibleTypes: [TaskType]

    var body: some View {
        Picker("Task Type", selection: $selectedTaskType) {
            ForEach(visibleTypes, id: \.self) { taskType in
                Text(taskType.rawValue.capitalized)
                    .tag(taskType)
            }
        }
        .pickerStyle(SegmentedPickerStyle())
        .onAppear {
            // Auto-select the first visible type if the current selection is not allowed
            if !visibleTypes.contains(selectedTaskType), let first = visibleTypes.first {
                selectedTaskType = first
            }
        }
    }
}

