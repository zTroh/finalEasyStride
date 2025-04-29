//
//  InspectorActionButtonView.swift
//  EasyStride
//
//  Created by Zlanny on 12/26/24.
//
//
//import SwiftUI
///// A customizable button component for displaying action buttons in the `InspectorView`.
///// This button is styled differently depending on the action type (edit or delete).
/////
///// - Parameters:
/////   - `iconName`: The system icon name to be displayed on the button.
/////   - `text`: The type of action, represented as an `IntrospectionActionButton`.
/////   - `action`: The closure executed when the button is tapped.
/////
///// ### Example Usage:
///// ```swift
///// ActionButton(iconName: "pencil", text: .edit) {
/////     print("Edit action triggered")
///// }
///// ```
//struct InspectorActionButtonView: View {
//    /// The name of the SF Symbol or custom icon to display in the button.
//    let iconName: String
//    
//    /// The action type (e.g., `.edit` or `.delete`) which determines the button's style.
//    let text: IntrospectionActionButton
//    var color: Color
//    /// The closure to execute when the button is tapped.
//    let action: () -> Void
//    
//    // MARK: - Body
//    var body: some View {
//        Button {
//            action() // Trigger the provided action closure.
//        } label: {
//            HStack {
//                // Icon displayed on the left side of the button.
//                SettingSectionIconView(iconName: iconName, color: getTextColor(for: color))
//                
//                // Label displayed next to the icon, derived from the action type.
//                MidStringView(
//                    title: text.rawValue.capitalized // Capitalize action type text (e.g., "Edit", "Delete").
//                )
//            }
//            .frame(maxWidth: .infinity, maxHeight: .infinity)
//            
//        }
//        .padding() // Add padding around the button.
//        .customButtonStyle(
//            color: getTextColor(for: color),
//            backGroundColor: text == .edit ? color : Color.red
//        ) // Custom styling based on the action type.
//    }
//}
//
//#Preview {
//    InspectorActionButtonView(iconName: "Delete", text: .delete, color: .green, action: {})
//}
