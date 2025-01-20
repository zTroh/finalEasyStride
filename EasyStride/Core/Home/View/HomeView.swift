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
    /// All curent day activities
    @Query(filter: ActivityTaskModel.currentPredicate()) private var currentActivities: [ActivityTaskModel]
    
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
            BackgroundColor()
            // Main content stack
            VStack(spacing: 0) {
                mainContent
                HomescreenMainContentView(
                    currentDay: currentDay.first,
                    reminders: reminders,
                    routines: routines, currentActivities: currentActivities,
                    homeVModel: homeVModel,
                    showingInspector: $showingInspector, animationStates: $animationStates
                )
                /// Displays a button to create all activities if no current day exists or if the current day's status is `.none`.
                if currentDay.isEmpty || currentDay.first?.status == Status.none {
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
                HStack {
                    if let firstDay = currentDay.first, let status = firstDay.status, status != .none {
                        EditStatusToggle(modelContext: modelContext,mainVModel: mainVModel, currentDay: currentDay.first, currentActivities: currentActivities, reminders: reminders, routines: routines, animationStates: $animationStates)
                            .padding()
                    }
                    Spacer()
                    if let firstDay = currentDay.first, let status = firstDay.status, status != .none {
                        CreateAllActivitiesView(displayReminder: $showTaskViewSheet)
                            .padding()
                    }
                },
                alignment: .bottomTrailing
                
            )
            .padding(.bottom)
            // Sheet for InspectorView
            .sheet(isPresented: $showingInspector, onDismiss: homeVModel.resetSelection) {
                HomescreenInspectorSheetView(homeVModel: homeVModel,mainVModel: mainVModel, currentDay: currentDay.first,currentActivities: currentActivities)
                    .presentationDetents([.medium, .large]) // Customizable detents for sheet size
                    .presentationBackgroundInteraction(.automatic) // Allows interactions with background content
                    .presentationCompactAdaptation(.sheet) // Adapts to sheet presentation
                    .presentationDragIndicator(.visible) // Displays drag indicator at the top
            }
            .sheet(isPresented: $showTaskViewSheet) {
                //            SectionTaskView()
                TodayTasksView()
            }
            // Application lifecycle event handlers
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in
                // Handle actions when the app enters the background
                handleAppDidEnterBackground()
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                // Handle actions when the app becomes active
                let today = Calendar.current.startOfDay(for: Date())
                if let  currentDay = currentDay.first {
                    if currentDay.date < today {
                        print("creante a new day from the inside ")
                        createNewDay(for: today)
                    }
                } else {
                    print("creante a new day")
                    createNewDay(for: today)
                }
                print("coming from the homescreen")
            }
            // Enforce dark mode for the view
            .preferredColorScheme(.light)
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
            message = mainVModel.accomplishedGoalMessages
        case .xmark:
            message = mainVModel.incompleteGoalMessages
        case .neutral:
            message = mainVModel.partiallyAccomplishedMessages
        default:
            message = mainVModel.headerMessage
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
        if currentDay.status == Status.none {
            print("im deleting from background home screen")
            modelContext.delete(currentDay)
            saveContext()
        }
    }
    
    /// Saves changes to the SwiftData context.
    private func saveContext() {
        do {
            try modelContext.save()
            print("Context saved successfully! home screen")
        } catch {
            print("Failed to save context: \(error.localizedDescription) home screen")
        }
    }
    private func createNewDay(for date: Date) {
        let newItem = EasyStride(
            date: date,
            dayOfMonth: Calendar.current.component(.day, from: date),
            status: Status.none,
            dateMarked: date
        )
        modelContext.insert(newItem)
        saveContext()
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

fileprivate struct EditStatusToggle: View {
    var modelContext: ModelContext
    var mainVModel: MainViewModel
    let currentDay: EasyStride?
    let currentActivities: [ActivityTaskModel]?
    let reminders: [ReminderDataModel]
    let routines: [RoutineDataModel]
    @Binding var animationStates: [(scale: CGFloat, offset: CGFloat, visible: Bool)]
    var body: some View {
        Button {
            withAnimation {
                triggerVibration(for: .impactOccurred)
                mainVModel.liveComplatedActivitySize = 0
                resetAnimationStates()
                changeStatus()
            }
        }label: {
            HeaderIconView(iconName: AppConstants.IconNames.edit, color: Color.white)
        }
    }
    
    /// Changes the status of the current day to `.none`.
    private func changeStatus() {
        withAnimation {
            guard let currentDay = currentDay else { return }
            autoDeselecteAllCurrentActivities()
            currentDay.status = Status.none
        }
        saveContext()
    }
    /// Resets the animation states for the icon row view.
    private func resetAnimationStates() {
        animationStates = Array(repeating: (3.0, -300, false), count: 3)
    }
    /// Automatically deselects all current activities for the given day status.
    private func autoDeselecteAllCurrentActivities() {
        guard let currentActivities = currentActivities else { return }
        // Update routines
        routines.forEach { routine in
            routine.status = .pending
            if let findCurrentItem = currentActivities.first(where: {$0.id == routine.id}){
                modelContext.delete(findCurrentItem)
            }
        }
        // Update reminders
        reminders.forEach { reminder in
            reminder.status = .pending
            if let findCurrentItem = currentActivities.first(where: {$0.id == reminder.id}){
                modelContext.delete(findCurrentItem)
            }
        }
        saveContext()
    }
    /// Saves changes to the SwiftData context.
    private func saveContext() {
        do {
            try modelContext.save()
            print("Context saved successfully!")
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
        }
    }
}


/// Preview for the HomeView, showcasing the integration of dependent environments.
#Preview {
    HomeView()
        .environment(SettingViewModel()) // Inject the settings environment.
        .environment(HistoryViewModel()) // Inject the history environment.
        .environment(AddActivityModelView()) // Inject the activity model environment.
}

