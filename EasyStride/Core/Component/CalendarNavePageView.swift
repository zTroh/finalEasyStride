import SwiftUI

// MARK: - NavigationPage Enum
/// Enum representing navigation options for the view.
enum CalendarNavigationPage: String, CaseIterable , Identifiable, Hashable {
    case week = "week"  // Navigation to the "week" view.
    case month = "month" // Navigation to the "month" view.
    var id: String { rawValue }
}

// MARK: - CalendarNavePageView
/// A custom navigation view that lets the user switch between "week" and "month" pages.
struct CalendarNavePageView: View {
    let currentPage: CalendarNavigationPage
    let color: Color
    @State private var selectedWidth: CGFloat = 50 // Tracks the width of the selected title
    var onSelect: (CalendarNavigationPage) -> Void
    var body: some View {
        HStack(spacing: AppConstants.Spacing.small) { // Horizontal layout with spacing.
            ForEach(CalendarNavigationPage.allCases, id: \ .rawValue) { page in
                Button {
                    triggerVibration(for: .impactOccurred)
                    onSelect(page)
                } label: {
                    VStack(spacing: 0) { // Vertical layout for button and underline.
                        createButton(title: page.rawValue.capitalized, page: page)
                            .background(GeometryReader { geo in
                                Color.clear.preference(key: WidthPreferenceKey.self, value: geo.size.width)
                            })
                            .onPreferenceChange(WidthPreferenceKey.self) { width in
                                if page == currentPage {
                                    selectedWidth = width
                                }
                            }
                        // Highlight underline for the selected page.
                        if page == currentPage {
                            underlineView(width: selectedWidth)
                        } else {
                            underlineClearView(width: selectedWidth)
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
    func createButton(title: String, page: CalendarNavigationPage) -> some View {
        HeaderTitleView(title: title, color: page == currentPage ? nil : color, bold: true)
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
    // MARK: - Underline View
      /// Creates the animated underline for the selected tab.
      private func underlineClearView(width: CGFloat) -> some View {
          RoundedRectangle(cornerRadius: AppConstants.Sizes.cornerRadius)
              .fill(Color.clear)
              .frame(width: width, height: 2) // Dynamically adjust width.
      }
    
}

// MARK: - Preference Key for Width Calculation
fileprivate struct WidthPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 50
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - Preview
/// Preview for the `CalendarNavePageView`.
#Preview {
    CalendarNavePageView(currentPage: .week, color: .blue, onSelect: {_ in }) // Preview with the initial selection as "week".
}
