import SwiftUI

// MARK: - CalendarNavePageView
/// A custom navigation view that lets the user switch between "week" and "month" pages.
struct CalendarNavePageView: View {
    var enableVibration: Bool = true
    @Binding var currentPage: CalendarNavigationPage
    let color: Color

    var body: some View {
        HStack(spacing: AppConstants.Spacing.medium) { // Horizontal layout with spacing.
            ForEach(CalendarNavigationPage.allCases, id: \ .rawValue) { page in
                if #available(iOS 26.0, *) {
                    Button {
                        if enableVibration {
                            triggerVibration(for: .impactOccurred)
                        }
						currentPage = currentPage == .week ? .month : .week
                    } label: {
                            createButton(title: page.rawValue.capitalized, page: page)
                    }
//                    .padding(.horizontal)
//                    .padding(.vertical, 5)
//                    .modifier(GlassEffectIfAvailableModifier(color: Color.clear))
                } else {
                    Button {
                        if enableVibration {
                            triggerVibration(for: .impactOccurred)
                        }
						currentPage = currentPage == .week ? .month : .week
                    } label: {
                        VStack(spacing: 0) { // Vertical layout for button and underline.
                            createButton(title: page.rawValue.capitalized, page: page)
                        }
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
    // MARK: - Underline View
      /// Creates the animated underline for the selected tab.
      private func underlineView(width: CGFloat) -> some View {
          RoundedRectangle(cornerRadius: AppConstants.Sizes.cornerRadius)
              .fill(
                  LinearGradient(
                      gradient: Gradient(colors: [Color.blue, Color.purple]),
                      startPoint: .leading,
                      endPoint: .trailing
                  )
              )
              .frame(width: width, height: 2) // Dynamically adjust width.
      }
}

// MARK: - Preview
/// Preview for the `CalendarNavePageView`.
#Preview {
	CalendarNavePageView(enableVibration: true, currentPage: .constant(.week), color: .blue) // Preview with the initial selection as "week".
}
