//
//  TaskTypePickerView.swift
//  EasyStride
//
//  Created by Zlanny on 1/4/25.
//

import SwiftUI

// Segmented Picker View
struct TaskTypePickerView: View {
    // Binding to the currently selected task type
    @Binding var selectedTaskType: TaskType

    var body: some View {
        Picker("Task Type", selection: $selectedTaskType) {
            ForEach(TaskType.allCases, id: \.self) { taskType in
                Text(taskType.rawValue.capitalized) // Display each case capitalized
                    .tag(taskType)
            }
        }
        .pickerStyle(SegmentedPickerStyle()) // Use segmented picker style
    }
}

#Preview {
    TaskTypePickerView(selectedTaskType: .constant(.today))
}
