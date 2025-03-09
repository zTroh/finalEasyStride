import SwiftUI

// MARK: - NavigationPage Enum
/// Enum representing navigation options for the view.
enum CalendarNagivationPage: String, CaseIterable {
    case week = "week"  // Navigation to the "week" view.
    case month = "month" // Navigation to the "month" view.
}

// MARK: - CalendarNavePageView
/// A custom navigation view that lets the user switch between "week" and "month" pages.
struct CalendarNavePageView: View {
    @Binding var navPage: CalendarNagivationPage // Binding to the currently selected navigation page.
    @Namespace private var nameSpace // Namespace for matched geometry animations.
    @State private var selectedWidth: CGFloat = 50 // Tracks the width of the selected title
    var color: Color
    var lineStyle: Color
    var body: some View {
        HStack(spacing: AppConstants.Spacing.small) { // Horizontal layout with spacing.
            ForEach(CalendarNagivationPage.allCases, id: \ .rawValue) { page in
                Button {
                    // Animate the transition when a navigation button is selected.
                    withAnimation {
                        triggerVibration(for: .impactOccurred)
                        navPage = page
                    }
                } label: {
                    VStack(spacing: 0) { // Vertical layout for button and underline.
                        createButton(title: page.rawValue.capitalized, page: page)
                            .background(GeometryReader { geo in
                                Color.clear.preference(key: WidthPreferenceKey.self, value: geo.size.width)
                            })
                            .onPreferenceChange(WidthPreferenceKey.self) { width in
                                if page == navPage {
                                    selectedWidth = width
                                }
                            }

                        // Highlight underline for the selected page.
                        if page == navPage {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(lineStyle) // Active color for the underline.
                                .frame(width: selectedWidth, height: 2) // Dynamically adjust width.
                                .matchedGeometryEffect(id: "navPage", in: nameSpace)
                        } else {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.clear)
                                .frame(width: selectedWidth, height: 2)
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
    func createButton(title: String, page: CalendarNagivationPage) -> some View {
        HeaderTitleView(title: title, color: page == navPage ? lineStyle : color, bold: true)
    }
}

// MARK: - Preference Key for Width Calculation
struct WidthPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 50
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - Preview
/// Preview for the `CalendarNavePageView`.
#Preview {
    CalendarNavePageView(navPage: .constant(.week), color: .white, lineStyle: .accentColor) // Preview with the initial selection as "week".
}
