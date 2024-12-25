
//
//  NavePageView.swift
//  EasyStride
//
//  Created by [Your Name] on [Date].
//

import SwiftUI

// MARK: - NavigationPage Enum
/// Enum representing navigation options for the view.
enum CalendarNagivationPage: String, CaseIterable {
    case week = "week"  // Navigation to the "week" view.
    case month = "month" // Navigation to the "month" view.
}

// MARK: - NavePageView
/// A custom navigation view that lets the user switch between "week" and "month" pages.
struct CalendarNavePageView: View {
    @Binding var navPage: CalendarNagivationPage // Binding to the currently selected navigation page.
    @Namespace private var nameSpace // Namespace for matched geometry animations.
    
    var body: some View {
        HStack(spacing: AppConstants.Spacing.medium) { // Horizontal layout with spacing.
            ForEach(CalendarNagivationPage.allCases, id: \.rawValue) { page in
                Button {
                    // Animate the transition when a navigation button is selected.
                    withAnimation {
                        navPage = page
                    }
                } label: {
                    VStack(spacing: AppConstants.Spacing.small) { // Vertical layout for button and underline.
                        createButton(title: page.rawValue.capitalized, page: page) // Create the navigation button.
                        
                        // Highlight underline for the selected page.
                        if page == navPage {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(AppConstants.Colors.appMain)) // Active color for the underline.
                                .frame(width: 50, height: 2) // Dimensions of the underline.
                                .matchedTransitionSource(id: "navPage", in: nameSpace) // Matched animation source.
                        } else {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.clear) // No color for non-selected pages.
                                .frame(width: 50, height: 2) // Dimensions of the underline.
                                .matchedTransitionSource(id: "navPage", in: nameSpace) // Matched animation source.
                        }
                    }
                }
            }
        }
        .padding(.bottom) // Add padding to the bottom of the navigation bar.
    }
    
    // MARK: - Create Button
    /// Helper function to create a navigation button with a title and color styling.
    /// - Parameters:
    ///   - title: The title of the button.
    ///   - page: The associated navigation page.
    /// - Returns: A view representing the navigation button.
    func createButton(title: String, page: CalendarNagivationPage) -> some View {
        VStack {
            HeaderTitleView(
                title: title,
                color: page == navPage ? Color(AppConstants.Colors.appMain) : Color.white, // Highlight if selected.
                bold: true // Bold text for better emphasis.
            )
        }
    }
}

// MARK: - Preview
/// Preview for the `NavePageView`.
#Preview {
    CalendarNavePageView(navPage: .constant(.week)) // Preview with the initial selection as "week".
}
