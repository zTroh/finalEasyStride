import SwiftUI
import SwiftData
//import Lottie

// MARK: - HomeView

/// The main view of the application.
///
/// - Displays a background with a header and main content.
/// - Manages navigation to other views such as the `InspectorView`.
struct HomeView: View {
    // MARK: - State Objects
    
    /// The ViewModel responsible for managing the state of the `HomeView`.
    @State private var homeVModel = HomeViewModel()
    /// SwiftData context for saving or modifying data.
    @Environment(\.modelContext) private var modelContext
    /// Environment object for accessing application settings.
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(MainViewModel.self)  private var mainVModel: MainViewModel
    @Query(filter: ReminderDataModel.currentPredicate()) private var reminders: [ReminderDataModel]
    //    @Query var routines: [RoutineDataModel]
    @Query(filter: RoutineDataModel.currentDayPredicate()) var routines: [RoutineDataModel]
    /// Tracks the currently selected day.
    @Query(filter: EasyStride.currentPredicate()) private var currentDay: [EasyStride]
    
    /// Indicates whether the settings view is currently being shown.
    @State private var showSettingsView = false
    @State private var sidePosition: CGFloat = 0
    /// Indicates whether the inspector sheet is currently being shown.
    @State private var showingInspector: Bool = false
    @State private var animationDirection: Edge = .leading
    @State private var showTaskViewSheet = false
    
    // MARK: - Body
    
    /// The main body of the `HomeView`.
    ///
    /// - Combines a background, main content, and navigation to the inspector sheet.
    /// - Monitors application lifecycle events such as entering the background or becoming active.
    var body: some View {
        ZStack {
            // Background gradient or animation
            BackgroundColor()
            
            // Main content stack
            VStack(spacing: 0) {
                mainContent
                HomescreenMainContentView(
                    currentDay: currentDay,
                    reminders: reminders,
                    routines: routines,
                    homeVModel: homeVModel,
                    showingInspector: $showingInspector
                )
                if let currentDay = currentDay.first, currentDay.status == Status.none{
                    CreateAllActivitiesView(displayReminder: $showTaskViewSheet)
                        .frame(maxWidth: .infinity, alignment: .bottomTrailing)
                        .padding()
                }
            }
            .onChange(of: currentDay.first?.status) { oldValue, newValue in
                if let newValue = newValue {
                    animationDirection = getAnimationDirection(for: newValue)
                } else {
                    animationDirection = .leading
                }
            }
        .overlay(
            ZStack {
                if let currentDay = currentDay.first, currentDay.status != Status.none{
                    CreateAllActivitiesView(displayReminder: $showTaskViewSheet)
                        .padding()
                }
            },
            alignment: .bottomTrailing
            
        )
        .padding(.bottom)
        // Sheet for InspectorView
        .sheet(isPresented: $showingInspector, onDismiss: homeVModel.resetSelection) {
            HomescreenInspectorSheetView(homeVModel: homeVModel, currentDay: currentDay.first, activeActivityCount: (reminders.count + routines.count))
                .presentationDetents([.medium, .large]) // Customizable detents for sheet size
                .presentationBackgroundInteraction(.automatic) // Allows interactions with background content
                .presentationCompactAdaptation(.sheet) // Adapts to sheet presentation
                .presentationDragIndicator(.visible) // Displays drag indicator at the top
        }
        .sheet(isPresented: $showTaskViewSheet) {
            SectionTaskView()
        }
        // Application lifecycle event handlers
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in
            // Handle actions when the app enters the background
            handleAppDidEnterBackground()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            // Handle actions when the app becomes active
            handleAppDidBecomeActive()
        }
        // Cleanup when the view disappears
        .onDisappear {
            // Perform necessary cleanup
        }
        // Enforce dark mode for the view
        .preferredColorScheme(.dark)
    }
    }
}

// MARK: - Subviews & Helpers

/// Extension for `HomeView` to organize subviews and helper methods.
extension HomeView {
    
    /// The main content of the `HomeView`.
    ///
    /// - Retrieves a dynamic message based on the current day's status using the `homeVModel`.
    /// - Displays the message in a `HeaderMessageView` styled with a white color and horizontal padding.
    ///
    /// Example of a header message:
    /// ```swift
    /// "Great Job! You completed all your tasks today!"
    /// ```
    private var mainContent: some View {
        let message: String
        let transition: AnyTransition = .asymmetric(
            insertion: .move(edge: animationDirection),
            removal: .move(edge: oppositeDirection(for: animationDirection))
        )
        
        switch currentDay.first?.status {
        case .checked:
            message = homeVModel.accomplishedGoalMessages
        case .xmark:
            message = homeVModel.incompleteGoalMessages
        case .neutral:
            message = homeVModel.partiallyAccomplishedMessages
        default:
            message = homeVModel.headerMessage
        }
        
        return HeaderMessage(message: message)
            .transition(transition)
            .id(currentDay.first?.status) // Force a new view instance.
            .animation(.easeInOut, value: currentDay.first?.status)
        
    }
    /// Returns the opposite direction of a given edge
    private func oppositeDirection(for edge: Edge) -> Edge {
        switch edge {
        case .top: return .bottom
        case .bottom: return .top
        case .leading: return .trailing
        case .trailing: return .leading
        }
    }
    /// Returns the direction for the animation based on the status
    private func getAnimationDirection(for status: Status) -> Edge {
        switch status {
        case .checked:
            return .top
        case .xmark:
            return .bottom
        case .neutral:
            return .leading
        case .none:
            return .trailing
        }
    }
    // MARK: - Helper Methods
    /// Handles the app entering the background.
    private func handleAppDidEnterBackground() {
        guard let currentDay = currentDay.first else { return }
        if currentDay.activities.isEmpty && currentDay.activities.isEmpty && currentDay.status == Status.none {
            modelContext.delete(currentDay)
            do {
                try modelContext.save() // Save the changes.
                print("Context saved successfully!") // Log success message.
            } catch {
                print("Failed to save context: \(error.localizedDescription)") // Log error details.
            }
        }
    }
    /// Handles the app becoming active, checking for day changes and triggering data refresh if needed.
    private func handleAppDidBecomeActive() {
        let userDefaults = UserDefaults.standard
        let currentDate = Date()
        
        // Check if the saved date matches the current date
        if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
           Calendar.current.isDate(lastSavedDate, inSameDayAs: currentDate) {
            return // No need to refetch
        }
        // CREATE THE LOGIC TO MAKE THE APP REFRESH HERE
    }
}

/// A view for displaying a header message.
///
/// The message is styled with padding and a white color for improved readability.
fileprivate struct HeaderMessage: View {
    /// The message text to display in the header.
    let message: String
    
    var body: some View {
        HeaderMessageView(message: message, color: Color.white) // Styled message view.
            .padding(.horizontal) // Add horizontal padding.
    }
}



/// Preview for the HomeView, showcasing the integration of dependent environments.
#Preview {
    HomeView()
        .environment(SettingViewModel()) // Inject the settings environment.
        .environment(HistoryViewModel()) // Inject the history environment.
        .environment(AddActivityModelView()) // Inject the activity model environment.
}

