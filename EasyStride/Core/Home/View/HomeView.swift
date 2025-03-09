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
    /// All curent day activities
//    @Query(filter: ActivityTaskModel.currentPredicate()) private var currentActivities: [ActivityTaskModel]
//    @Query(filter: ActivityTaskModel.returnReminderAndRoutines()) private var activities: [ActivityTaskModel]
    /// Indicates whether the settings view is currently being shown.
    @State private var showSettingsView = false
    @State private var sidePosition: CGFloat = 0
    /// Indicates whether the inspector sheet is currently being shown.
    @State private var showingInspector: Bool = false
    @State private var animationDirection: Edge = .leading
    @State private var showTaskViewSheet = false
    @State private var refranchItem: Bool = false
    /// Array to track animation states for scaling, offsetting, and visibility.
    @State private var animationStates: [(scale: CGFloat, offset: CGFloat, visible: Bool)] = Array(repeating: (3.0, -300, false), count: 3)
    // MARK: - Body
    
    /// The main body of the `HomeView`.
    ///
    /// - Combines a background, main content, and navigation to the inspector sheet.
    /// - Monitors application lifecycle events such as entering the background or becoming active.
    var body: some View {
        ZStack {
            // Background gradient or animation
           if settingVModel.backgroundColor() == .dark {
               BackgroundColor()
            }
            // Main content stack
            VStack(spacing: AppConstants.Spacing.small) {
                mainContent
                HomescreenMainContentView(activities: mainVModel.routineAndReminder ?? [], homeVModel: homeVModel,
                                          showingInspector: $showingInspector, animationStates: $animationStates
                )
                /// Displays a button to create all activities if no current day exists or if the current day's status is `.none`.
                if mainVModel.dayStatus == nil || mainVModel.dayStatus?.status == Status.none {
                    CreateAllActivitiesView(displayReminder: $showTaskViewSheet, color: settingVModel.selectedAccentColor)
                        .frame(maxWidth: .infinity, alignment: .bottomTrailing)
                        .padding()
                }
            }
            .onChange(of: mainVModel.dayStatus) { oldValue, newValue in
                if let newValue = newValue {
                    animationDirection = getAnimationDirection(for: newValue.status ?? Status.none)
                } else {
                    animationDirection = .leading
                }
            }
            .overlay(
                HStack {
                    if let firstDay = mainVModel.dayStatus, let status = firstDay.status, status != .none {
                        EditStatusToggle(modelContext: modelContext,mainVModel: mainVModel, activities: mainVModel.routineAndReminder, animationStates: $animationStates, color: settingVModel.selectedAccentColor)
                            .padding()
                    }
                    Spacer()
                    if let firstDay = mainVModel.dayStatus, let status = firstDay.status, status != .none {
                        CreateAllActivitiesView(displayReminder: $showTaskViewSheet, color: settingVModel.selectedAccentColor)
                            .padding()
                    }
                },
                alignment: .bottomTrailing
                
            )
            // Sheet for InspectorView
            .sheet(isPresented: $showingInspector, onDismiss: homeVModel.resetSelection) {
                HomescreenInspectorSheetView(homeVModel: homeVModel,mainVModel: mainVModel, color: settingVModel.selectedAccentColor)
                    .presentationDetents([.medium, .large]) // Customizable detents for sheet size
                    .presentationBackgroundInteraction(.automatic) // Allows interactions with background content
                    .presentationCompactAdaptation(.sheet) // Adapts to sheet presentation
                    .presentationDragIndicator(.visible) // Displays drag indicator at the top
            }
            .sheet(isPresented: $showTaskViewSheet) {
                //            SectionTaskView()
                TodayTasksView(passingEditActivity: nil)
            }
            // Enforce dark mode for the view
            .preferredColorScheme(.light)
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            // this function will make user current home activities change if they reopen the app without close it
            getCurrentActivities()
            getUserDefaultMessages()
        }
    }
}

// MARK: - Subviews & Helpers

/// Extension for `HomeView` to organize subviews and helper methods.
extension HomeView {
    private func getCurrentActivities() {
        // Handle actions when the app enters the background
        let userDefaults = UserDefaults.standard
        let currentDate = Date()
        if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentActivities) as? Date,
           Calendar.current.isDate(lastSavedDate, inSameDayAs: currentDate) {
            mainVModel.complatedActivity = userDefaults.integer(forKey: AppConstants.UserDefault.AppStorage.complatedActivity)
            mainVModel.numberOfActivity = userDefaults.integer(forKey: AppConstants.UserDefault.AppStorage.numberOfActivity)
            
            print("complated activity: \(mainVModel.complatedActivity)")
            print("number of activity: \(mainVModel.numberOfActivity)")
        }
    }
    // MARK: - Fetch User Default Messages in Background
    /// Fetches or generates default messages for the current date.
    /// Runs in the background and updates the UI on the main thread.
    private func getUserDefaultMessages() {
        DispatchQueue.global(qos: .background).async {
            let userDefaults = UserDefaults.standard
            let currentDate = Date()
            let calendar = Calendar.current

            // Fetch the last saved date from UserDefaults
            if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
               calendar.isDate(lastSavedDate, inSameDayAs: currentDate) {
                return // ✅ Skip re-generating messages if already set for today
            }
            // ✅ Generate new messages with a default fallback to prevent crashes
            let newAccomplishedGoalMessages = AppConstants.AppMessage.accomplishedGoalMessages.randomElement() ?? "Keep pushing towards your goals!"
            let newIncompleteGoalMessages = AppConstants.AppMessage.incompleteGoalMessages.randomElement() ?? "Don't give up, tomorrow is another chance!"
            let newPartiallyAccomplishedMessages = AppConstants.AppMessage.partiallyAccomplishedMessages.randomElement() ?? "You're making progress, keep it up!"
            let newHeaderMessage = AppConstants.AppMessage.headerMessage.randomElement() ?? "Stay focused and keep striving!"

            // ✅ Move UI updates to the main thread safely
            DispatchQueue.main.async {
                self.mainVModel.accomplishedGoalMessages = newAccomplishedGoalMessages
                self.mainVModel.incompleteGoalMessages = newIncompleteGoalMessages
                self.mainVModel.partiallyAccomplishedMessages = newPartiallyAccomplishedMessages
                self.mainVModel.headerMessage = newHeaderMessage
            }

            // ✅ Store messages in UserDefaults efficiently
            userDefaults.set(currentDate, forKey: AppConstants.UserDefault.AppStorage.currentDate)
            userDefaults.set(newAccomplishedGoalMessages, forKey: AppConstants.UserDefault.AppStorage.accomplishedGoalMessages)
            userDefaults.set(newIncompleteGoalMessages, forKey: AppConstants.UserDefault.AppStorage.incompleteGoalMessages)
            userDefaults.set(newPartiallyAccomplishedMessages, forKey: AppConstants.UserDefault.AppStorage.partiallyAccomplishedMessages)
            userDefaults.set(newHeaderMessage, forKey: AppConstants.UserDefault.AppStorage.headerMessage)

            // ✅ Ensure data is saved immediately
            userDefaults.synchronize()
        }
    }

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
        
        switch mainVModel.dayStatus?.status {
        case .checked:
            message = mainVModel.accomplishedGoalMessages
        case .xmark:
            message = mainVModel.incompleteGoalMessages
        case .neutral:
            message = mainVModel.partiallyAccomplishedMessages
        default:
            message = mainVModel.headerMessage
        }
        
        return HeaderMessage(message: message, color: settingVModel.backgroundColor() == .dark ? .white : .black)
            .transition(transition)
            .id(mainVModel.dayStatus?.status) // Force a new view instance.
            .animation(.easeInOut, value: mainVModel.dayStatus?.status)
        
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
            return .leading
        case .xmark:
            return .trailing
        case .neutral:
            return .leading
        case .none:
            return .trailing
        }
    }
}

/// A view for displaying a header message.
///
/// The message is styled with padding and a white color for improved readability.
fileprivate struct HeaderMessage: View {
    /// The message text to display in the header.
    let message: String
    var color: Color
    var body: some View {
        HeaderMessageView(message: message, color: color) // Styled message view.
            .padding(.horizontal) // Add horizontal padding.
    }
}

fileprivate struct EditStatusToggle: View {
    var modelContext: ModelContext
    var mainVModel: MainViewModel
    let activities: [ActivityTaskModel]?
    @Binding var animationStates: [(scale: CGFloat, offset: CGFloat, visible: Bool)]
    var color: Color
    var body: some View {
        Button {
            withAnimation {
                triggerVibration(for: .impactOccurred)
                mainVModel.complatedActivity = 0
                resetAnimationStates()
                changeStatus()
            }
        }label: {
            HeaderIconView(iconName: AppConstants.IconNames.edit, color: color)
        }
    }
    
    /// Changes the status of the current day to `.none`.
    private func changeStatus() {
        withAnimation {
            autoDeselecteAllCurrentActivities()
            mainVModel.dayStatus?.status = Status.none
        }
        saveContext(modelContext: modelContext)
    }
    /// Resets the animation states for the icon row view.
    private func resetAnimationStates() {
        animationStates = Array(repeating: (3.0, -300, false), count: 3)
    }
    /// Automatically deselects all current activities for the given day status.
    private func autoDeselecteAllCurrentActivities() {
        activities?.forEach { activity in
            activity.isComplete = .pending
            activity.isCompleteString = false
        }
    }
}


///// Preview for the HomeView, showcasing the integration of dependent environments.
//#Preview {
//    HomeView()
//        .environment(SettingViewModel()) // Inject the settings environment.
//        .environment(HistoryViewModel()) // Inject the history environment.
//        .environment(AddActivityModelView()) // Inject the activity model environment.
//}
//
