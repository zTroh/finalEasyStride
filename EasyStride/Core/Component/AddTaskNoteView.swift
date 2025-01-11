//
//  AddTaskNoteView.swift
//  EasyStride
//
//  Created by Zlanny on 1/4/25.
//

import SwiftUI

struct AddTaskNoteView: View {
    @State private var isExpanded: Bool = false // Tracks whether the section is expanded
    var color: Color?
    @Binding var notes: String     // Holds the input for notes
        
        var body: some View {
            VStack(alignment: .leading, spacing: 8) {
                // Header Section
                Button(action: {
                    withAnimation(.easeInOut) {
                        isExpanded.toggle() // Toggle expansion
                    }
                }) {
                    HStack {
                        SettingSectionIconView(iconName: "plus.circle", color: getTextColor(for: color ?? .white))
                            .fontWeight(.bold)
                        MidStringView(title: isExpanded ? "Add Note" : "Any details?", color: getTextColor(for: color ?? .white))
                        Spacer()
                        SettingSectionIconView(iconName: isExpanded ? "chevron.up" : "chevron.down", color: getTextColor(for: color ?? .white))
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .padding()
                    .foregroundColor(.white)
                    .background(Color (color ?? .red))
                }
                // Expanded Content
                if isExpanded {
                    TextField("Add notes, meeting links or phone numbers...", text: $notes)
                        .padding()
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .background(Color.gray.opacity(0.4))
            .cornerRadius(AppConstants.Sizes.cornerRadius)
        }
}

#Preview {
    AddTaskNoteView(notes: .constant("Hello World!"))
}
