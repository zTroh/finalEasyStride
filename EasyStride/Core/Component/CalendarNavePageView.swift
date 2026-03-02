import SwiftUI

// MARK: - CalendarNavePageView
/// A custom navigation view that lets the user switch between "week" and "month" pages.
struct CalendarNavePageView: View {
    var enableVibration: Bool = true
    @Binding var currentPage: CalendarNavigationPage
    var body: some View {
        HStack(spacing: AppConstants.Spacing.medium) { // Horizontal layout with spacing.
            ForEach(CalendarNavigationPage.allCases, id: \ .rawValue) { page in
					HapticToolbarButton(
						inAppHaptics: enableVibration, color: nil) {
							createButton(title: page.rawValue.capitalized, page: page)
						} action: {
							DispatchQueue.main.async {
								currentPage = currentPage == .week ? .month : .week
							}
						}
            }
        }
    }
    
    // MARK: - Create Button
    /// Helper function to create a navigation button with a title and color styling.
    /// - Parameters:
    ///   - title: The title of the button.
    ///   - page: The associated navigation page.
    /// - Returns: A view representing the navigation button.
    func createButton(title: String, page: CalendarNavigationPage, color: Color = .gray) -> some View {
        HeaderTextView(title: title, color: page == currentPage ? nil : color, bold: true)
    }

}

// MARK: - Preview
/// Preview for the `CalendarNavePageView`.
#Preview {
	CalendarNavePageView(enableVibration: true, currentPage: .constant(.week)) // Preview with the initial selection as "week".
}

