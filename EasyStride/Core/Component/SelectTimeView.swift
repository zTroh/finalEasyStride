//
//  SelectTimeView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

//
//  SelectTimeView.swift
//  EasyStride
//
//  Created by [Your Name] on [Today's Date].
//

import SwiftUI

/// A view that allows users to select a specific time using a `DatePicker`.
/// Includes an optional label to describe the purpose of the time selection.
struct SelectTimeView: View {
    // MARK: - Bindings
    /// A binding to the selected start date, allowing real-time updates as the user selects a time.
    @Binding var startDate: Date
    
    // MARK: - State
    var color: Color?
    
    // MARK: - Body
    var body: some View {
        HStack {
            // DatePicker for selecting the time
            DatePicker(
                selection: $startDate, // Bind to the selected date
                displayedComponents: [.hourAndMinute] // Show only hour and minute picker
            ) {
                // Optional label displayed next to the picker
                DefaultTextView(title: "Time", color: color)
            }
        }
    }
}

// MARK: - Preview
#Preview {
    // Preview example with a constant date value
    SelectTimeView(startDate: .constant(Date()))
}
