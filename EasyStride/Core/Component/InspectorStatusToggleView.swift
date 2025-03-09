//
//  InspectorStatusToggleView.swift
//  EasyStride
//
//  Created by Zlanny on 12/26/24.
//

import SwiftUI
// MARK: - Status Toggle
/// A toggle for switching the completion status of an activity.
struct InspectorStatusToggleView: View {
    /// The current status of the item.
    let status: CompletionStatus
    let color: Color
    
    /// Action to perform when the status is toggled.
    let onToggle: () -> Void
    
    var body: some View {
        Button {
            onToggle() // Trigger the provided action closure.
        } label: {
            HStack {
                // Icon displayed on the left side of the button.
                SettingSectionIconView(iconName: status == .complete ? AppConstants.IconNames.progressIndicator  : AppConstants.IconNames.check, color:
                                        status == .complete ? .white :  getTextColor(for: color))
                
                // Label displayed next to the icon, derived from the action type.
                MidStringView(
                    title: status == .complete ? "Incomplete" : "Conplate", color:
                        status == .complete ? .white :  getTextColor(for: color))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
        }
        .padding() // Add padding around the button.
        .customButtonStyle(
            color: getTextColor(for: color),
            backGroundColor: status == .complete ? .gray : color
        ) // Custom styling based on the action type.
    }
}

#Preview {
    InspectorStatusToggleView(status: .complete, color: Color(AppConstants.Colors.checkStatusColor), onToggle: {})
}
