import SwiftUI
import Vortex
import SwiftData
import Shimmer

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
    
    /// Tracks the currently selected day.
    @State private var currentDay: EasyStride?
    
    /// Indicates whether the settings view is currently being shown.
    @State private var showSettingsView = false
    @State private var sidePosition: CGFloat = 0
    /// Indicates whether the inspector sheet is currently being shown.
    @State private var showingInspector: Bool = false
    @State private var animationDirection: Edge = .leading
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
            VStack {
                mainContent
                MainContent(
                    homeVModel: homeVModel,
                    passUpCurrentDay: $currentDay,
                    showingInspector: $showingInspector, sidePosition: $sidePosition
                )
            }
            .onChange(of: currentDay?.status) { oldValue, newValue in
                if let newValue = newValue {
                    animationDirection = getAnimationDirection(for: newValue)
                } else {
                    animationDirection = .leading
                }
            }
        }
        // Sheet for InspectorView
        .sheet(isPresented: $showingInspector, onDismiss: homeVModel.resetSelection) {
            InspectorView(homeVModel: homeVModel, currentDay: currentDay, sidePosition: $sidePosition)
                .presentationDetents([.medium, .large]) // Customizable detents for sheet size
                .presentationBackgroundInteraction(.automatic) // Allows interactions with background content
                .presentationCompactAdaptation(.sheet) // Adapts to sheet presentation
                .presentationDragIndicator(.visible) // Displays drag indicator at the top
        }
        // Application lifecycle event handlers
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in
            // Handle actions when the app enters the background
            guard let currentDay = currentDay else { return }
            
            if currentDay.activities.isEmpty && currentDay.activities.isEmpty && currentDay.status == Status.none {
                modelContext.delete(currentDay)
                print("why this shit happens")
                do {
                    try modelContext.save() // Save the changes.
                    print("Context saved successfully!") // Log success message.
                } catch {
                    print("Failed to save context: \(error.localizedDescription)") // Log error details.
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            // Handle actions when the app becomes active
            let userDefaults = UserDefaults.standard
            let currentDate = Date()
            // Check if there are saved messages for the current date in UserDefaults.
            if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
               Calendar.current.isDate(lastSavedDate, inSameDayAs: currentDate) {
                return
            }
            currentDay = nil
            
        }
        // Cleanup when the view disappears
        .onDisappear {
            // Perform necessary cleanup
        }
        // Enforce dark mode for the view
        .preferredColorScheme(.dark)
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
        
        switch currentDay?.status {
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
            .id(currentDay?.status) // Force a new view instance.
            .animation(.easeInOut, value: currentDay?.status)
        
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
    
}
// MARK: - Inspector View
/// A view for displaying detailed information about selected reminders or routines.
/// - Provides options to edit or delete the selected item.
/// - Supports navigation and dynamic updates based on the selected item.
fileprivate struct InspectorView: View {
    // MARK: - Properties
    
    /// ViewModel for managing the state and logic of the home view.
    var homeVModel: HomeViewModel
    
    /// Represents the current day information.
    let currentDay: EasyStride?
    
    /// Environment property for dismissing the current presentation.
    @Environment(\.presentationMode) var presentationMode
    
    /// SwiftData context for saving or modifying data.
    @Environment(\.modelContext) private var modelContext
    
    /// Tracks whether the edit activity sheet is being presented.
    @State private var editeActivity = false
    /// Position of the content area when dragged.
    @Binding var sidePosition: CGFloat
    
    // MARK: - Body
    var body: some View {
        NavigationView {
            ZStack {
                // Background color based on the selected item
                selectedItemBackground
                
                VStack(spacing: AppConstants.Spacing.medium) {
                    // MARK: - Display Details for Reminder or Routine
                    
                    /// Display the details of a selected reminder if available.
                    if let reminder = homeVModel.selectedReminder {
                        detailSection(
                            content: ReminderDetailView(reminder: reminder),
                            status: reminder.status,
                            onStatusChange: { toggleReminderCompletion(reminder) }
                        )
                    }
                    
                    /// Display the details of a selected routine if available.
                    if let routine = homeVModel.selectedRoutine {
                        detailSection(
                            content: RoutineDetailView(routine: routine),
                            status: routine.status,
                            onStatusChange: { toggleCompletion(for: routine) }
                        )
                    }
                    
                    Divider()
                    
                    // MARK: - Action Buttons
                    /// Displays buttons for editing or deleting the selected item.
                    actionButtons
                }
                .padding(.horizontal)
                .navigationBarTitleDisplayMode(.inline)
                .navigationTitle(
                    homeVModel.selectedReminder != nil ? "Reminder Details" : "Routine Details"
                )
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        CloseButton(presentationMode: presentationMode, rouitne: homeVModel.selectedRoutine, reminder: homeVModel.selectedReminder)
                    }
                }
                .sheet(isPresented: $editeActivity) {
                    RepeatedActivityView()
                }
            }
        }
    }
    
}

// MARK: - Reminder Detail View
/// Displays detailed information about a reminder.
fileprivate struct ReminderDetailView: View {
    /// The reminder to display details for.
    let reminder: ReminderDataModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
            MainTextView(title: reminder.activities.name, bigZise: true,color: getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray))
            VStack(alignment: .leading) {
                SubTextView(title: getMonthAndYear(from: reminder.date),bigZise: true, color: getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray))
                if let time = reminder.time {
                    SubTextView(title: getTime(from: time),bigZise: true, color: getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray))
                }
            }
        }
    }
}

// MARK: - Routine Detail View
/// Displays detailed information about a routine.
fileprivate struct RoutineDetailView: View {
    /// The routine to display details for.
    let routine: RoutineDataModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
            MainTextView(title: routine.title.name,bigZise: true, color: getTextColor(for: Color(hex: routine.colorHex) ?? Color.gray))
            HStack {
//                ForEach(routine.selectedDays, id: \.rawValue) { day in
//                    SubTextView(title: day.rawValue.capitalized,bigZise: true, color: getTextColor(for: Color(hex: routine.colorHex) ?? Color.gray))
//                }
                ForEach(routine.selectedDays.compactMap { DayOfWeek(rawValue: Int($0) ?? 0) }, id: \.rawValue) { day in
                    SubTextView(
                        title: day.day.capitalized,
                        bigZise: true,
                        color: getTextColor(for: Color(hex: routine.colorHex) ?? Color.gray)
                    )
                }

            }
        }
    }
}

// MARK: - Status Toggle
/// A toggle for switching the completion status of an activity.
fileprivate struct StatusToggle: View {
    /// The current status of the item.
    let status: ReminderStatus
    
    /// Action to perform when the status is toggled.
    let onToggle: () -> Void
    
    var body: some View {
        CheckBoxIconView(iconName: status == .complete ? "checkmark.circle.fill" : "circle.fill", size: true)
            .colorMultiply(status == .complete ? Color.green : Color.white)
            .overlay {
                Circle()
                    .stroke(Color.white, lineWidth: 2)
            }
            .onTapGesture(perform: onToggle)
    }
}

// MARK: - Subviews
extension InspectorView {
    /// A reusable section for displaying details of a reminder or routine.
    /// - Parameters:
    ///   - content: The detailed view to display.
    ///   - status: The completion status of the item.
    ///   - onStatusChange: Action to perform when the status is toggled.
    private func detailSection(
        content: some View,
        status: ReminderStatus,
        onStatusChange: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.medium) {
            HStack {
                content
                Spacer()
                StatusToggle(status: status, onToggle: onStatusChange)
            }
        }
    }
    
    /// Displays buttons for editing or deleting the selected activity.
    private var actionButtons: some View {
        HStack(spacing: AppConstants.Spacing.medium) {
            ActionButton(
                iconName: AppConstants.IconNames.edit,
                text: .edit
            ) {
                editeActivity.toggle()
            }
            
            ActionButton(
                iconName: AppConstants.IconNames.trashCan,
                text: .delete
            ) {
                deleteActivity()
            }
        }
    }
    
    // MARK: - Subviews
    /// Background color based on the selected reminder or routine
    private var selectedItemBackground: some View {
        Group {
            if let reminder = homeVModel.selectedReminder {
                Color(hex: reminder.colorHex)?.opacity(0.2)
            } else if let routine = homeVModel.selectedRoutine {
                Color(hex: routine.colorHex)?.opacity(0.2)
            } else {
                Color.clear
            }
        }
        .ignoresSafeArea() // Ensures the background fills the entire screen
    }
}
/// A close button for the navigation toolbar.
fileprivate struct CloseButton: View {
    @Binding var presentationMode: PresentationMode
    let rouitne: RoutineDataModel?
    let reminder: ReminderDataModel?
    
    var body: some View {
        Button {
            $presentationMode.wrappedValue.dismiss()
        } label: {
            SubHeaderIconView(iconName: AppConstants.IconNames.exitXmark, color: selectedItemBackground)
        }
    }
    
    // MARK: - Subviews
    /// Background color based on the selected reminder or routine
    private var selectedItemBackground: Color {
        if let reminder = reminder {
            getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray)
        } else if let routine = rouitne {
            getTextColor(for: Color(hex: routine.colorHex) ?? Color.gray)
        } else {
            Color.clear
        }
    }
}

// MARK: - Helpers
extension InspectorView {
    
    /// Toggles the completion status of a reminder.
    /// - Parameter reminder: The reminder whose status needs to be toggled.
    /// - Action:
    ///   - If the current status is `.complete`, it is changed to `.pending`.
    ///   - If the current status is `.pending`, it is changed to `.complete`.
    /// - Animation: Includes an animation for the toggle effect.
    private func toggleReminderCompletion(_ reminder: ReminderDataModel) {
        withAnimation {
            if reminder.status == .complete {
                let newItem = reminder
                newItem.status = .pending
            } else {
                let newItem = reminder
                newItem.status = .complete
                if currentDay != nil {
                    if currentDay?.status == Status.none {
                        currentDay?.status = Status.neutral
                    }
                }
            }
            
            if currentDay == nil {
                let currentDate = Date()
                let item = EasyStride(date: currentDate, dayOfMonth: Calendar.current.component(.day, from: currentDate), status: Status.neutral, dateMarked: currentDate)
                modelContext.insert(item)
            }
            
            saveContext() // Persist the status change to the SwiftData context.
        }
    }
    
    /// Toggles the completion status of a routine.
    /// - Parameter routine: The routine whose status needs to be toggled.
    /// - Action:
    ///   - Updates the routine's status.
    ///   - Synchronizes the current day's activities based on the updated status.
    /// - Animation: Includes an animation for the toggle effect.
    private func toggleCompletion(for repeated: RoutineDataModel) {
        withAnimation {
            // Toggle the status of the repeated activity
            let updatedStatus: ReminderStatus = repeated.status == .complete ? .pending : .complete
            updateStatus(for: repeated, to: updatedStatus)
            
            // Update the current day's activities
            updateCurrentDay(for: repeated)
            
            // Save the updated context
            saveContext()
        }
    }
    /// Updates the status of the given repeated activity.
    /// - Parameters:
    ///   - repeated: The `RoutineDataModel` to update.
    ///   - newStatus: The new `Status` to apply.
    private func updateStatus(for repeated: RoutineDataModel, to newStatus: ReminderStatus) {
        // Ensure the activity's status is updated safely
        repeated.status = newStatus
    }
    
    
    /// Updates the `currentDay` with the specified repeated activity.
    /// - Parameter repeated: The `RoutineDataModel` representing the repeated activity.
    private func updateCurrentDay(for repeated: RoutineDataModel) {
        // Ensure the current day exists
        if let currentDay = currentDay {
            // Handle case when the repeated activity is marked as pending
            if repeated.status == .pending {
                // Remove the activity from the current day's activities
                currentDay.activities.removeAll { $0.id == repeated.id }
            } else {
                // Add the activity to the current day's activities if marked as complete
                let activityEmoji = ActivityEmoji(id: repeated.id, name: repeated.title.name)
                if !currentDay.activities.contains(where: { $0.id == activityEmoji.id }) {
                    currentDay.activities.append(activityEmoji)
                }
                // Update the status of the current day if needed
                if currentDay.status == Status.none {
                    currentDay.status = .neutral
                }
            }
        } else {
            // Handle case when there is no `currentDay`
            createNewCurrentDay(with: repeated)
        }
    }
    /// Creates a new `EasyStride` instance for the current day with the given repeated activity.
    /// - Parameter repeated: The `RoutineDataModel` representing the repeated activity.
    private func createNewCurrentDay(with repeated: RoutineDataModel) {
        // Get the current date
        let currentDate = Date()
        
        // Create a new `EasyStride` instance
        let newDay = EasyStride(
            date: currentDate,
            dayOfMonth: Calendar.current.component(.day, from: currentDate),
            status: .neutral,
            dateMarked: currentDate
        )
        
        // Add the repeated activity as an `ActivityEmoji`
        let actionActivity = ActivityEmoji(id: repeated.id, name: repeated.title.name)
        newDay.activities.append(actionActivity)
        
        // Insert the new `EasyStride` into the model context
        modelContext.insert(newDay)
    }
    /// Deletes the selected activity, whether it is a reminder or routine.
    /// - Action:
    ///   - If a reminder is selected, it is deleted from the context.
    ///   - If a routine is selected, it is deleted from the context.
    /// - Note: Dismisses the presentation once the deletion is complete.
    private func deleteActivity() {
        if let reminder = homeVModel.selectedReminder {
//            modelContext.delete(reminder) // Remove the reminder from SwiftData.
            reminder.isDeleted = true
            
        } else if let routine = homeVModel.selectedRoutine {
            modelContext.delete(routine) // Remove the routine from SwiftData.
//            routine.isDeleted = true 
        }
        saveContext()
        
        presentationMode.wrappedValue.dismiss() // Dismiss the current sheet or view.
    }
    
    /// Saves changes to the SwiftData context.
    /// - Action:
    ///   - Attempts to persist changes made to the data model.
    /// - Error Handling:
    ///   - Prints an error message if the save operation fails.
    private func saveContext() {
        do {
            try modelContext.save() // Save the changes.
            print("Context saved successfully!") // Log success message.
        } catch {
            print("Failed to save context: \(error.localizedDescription)") // Log error details.
        }
    }
}

/// Enumeration representing the types of actions available in the `InspectorView`.
/// - `edit`: Represents an edit action.
/// - `delete`: Represents a delete action.
enum IntrospectionActionButton: String {
    case edit   /// Action for editing an item.
    case delete /// Action for deleting an item.
}

/// A customizable button component for displaying action buttons in the `InspectorView`.
/// This button is styled differently depending on the action type (edit or delete).
///
/// - Parameters:
///   - `iconName`: The system icon name to be displayed on the button.
///   - `text`: The type of action, represented as an `IntrospectionActionButton`.
///   - `action`: The closure executed when the button is tapped.
///
/// ### Example Usage:
/// ```swift
/// ActionButton(iconName: "pencil", text: .edit) {
///     print("Edit action triggered")
/// }
/// ```
fileprivate struct ActionButton: View {
    /// The name of the SF Symbol or custom icon to display in the button.
    let iconName: String
    
    /// The action type (e.g., `.edit` or `.delete`) which determines the button's style.
    let text: IntrospectionActionButton
    
    /// The closure to execute when the button is tapped.
    let action: () -> Void
    
    // MARK: - Body
    var body: some View {
        Button {
            action() // Trigger the provided action closure.
        } label: {
            HStack {
                // Icon displayed on the left side of the button.
                SettingSectionIconView(iconName: iconName)
                
                // Label displayed next to the icon, derived from the action type.
                MidStringView(
                    title: text.rawValue.capitalized // Capitalize action type text (e.g., "Edit", "Delete").
                )
            }
            
        }
        .padding() // Add padding around the button.
        .customButtonStyle(
            color: .white,
            backGroundColor: text == .edit ? Color.green : Color.red
        ) // Custom styling based on the action type.
        
        .shadow(color: .white, radius: 1)
    }
}

/// A View representing the main content area of the `HomeView`.
/// It manages the display of reminders and repeated tasks, along with animations and gestures.
fileprivate struct MainContent: View {
    // MARK: - Properties
    
    /// Query for fetching the current day's EasyStride data.
    @Query private var currentDay: [EasyStride]
    @Query(filter: ReminderDataModel.currentPredicate()) private var reminders: [ReminderDataModel]
    @Query var routines: [RoutineDataModel]
//    @Query(filter: RoutineDataModel.currentDayPredicate()) var todayRoutines: [RoutineDataModel]
//    @Query(filter: RoutineDataModel.currentDayPredicate()) var routines: [RoutineDataModel]
    /// Environment object for accessing application settings.
    @Environment(SettingViewModel.self) private var settingVModel
    
    /// Access to the SwiftData context.
    @Environment(\.modelContext) private var modelContext
    
    /// Home view model for managing application state.
    var homeVModel: HomeViewModel
    
    /// Binding to pass the current day back to the parent view.
    @Binding var passUpCurrentDay: EasyStride?
    
    /// Binding to control the display of the inspector sheet.
    @Binding var showingInspector: Bool
    
    /// Array to track animation states for scaling, offsetting, and visibility.
    @State private var animationStates: [(scale: CGFloat, offset: CGFloat, visible: Bool)] = Array(repeating: (3.0, -300, false), count: 3)
    
    /// Position of the content area when dragged.
    @Binding var sidePosition: CGFloat
    
    /// Offset for drag gestures.
    @State private var dragOffset: CGSize = .zero
    /// Initializer to set required bindings and initialize the query.
    init(homeVModel: HomeViewModel, passUpCurrentDay: Binding<EasyStride?>, showingInspector: Binding<Bool>, sidePosition: Binding<CGFloat>) {
        self.homeVModel = homeVModel
        self._passUpCurrentDay = passUpCurrentDay
        self._showingInspector = showingInspector
        self._currentDay = Query(filter: EasyStride.currentPredicate())
        self._sidePosition = sidePosition
    }
    
    
    // MARK: - Body
    var body: some View {
        ZStack {
            VStack {
                // Display reminders and repeated tasks.
                if sidePosition == 0 {
                    DisplayBothRepeatAndReminderActivityView(
                        homeVModel: homeVModel,
                        riminders: reminders, routines: routines,
                        currentDay: passUpCurrentDay,
                        dragOffset: $dragOffset, sidePosition: $sidePosition,
                        showingInspector: $showingInspector
                    )
                } else {
                    Spacer()
                }
                
                // Show the answer status or icon row.
                if let firstDay = currentDay.first, let status = firstDay.status, status != .none {
                    AnswerStatus(
                        image: homeVModel.convert(dayStatus: status),
                        color: settingVModel.returnStatusColor(dayStatus: status),
                        sidePosition: sidePosition
                    )
                    .onTapGesture { handleStatusTap() }
                    .onAppear { passUpCurrentDay = firstDay }
                    Spacer()
                } else {
                    Spacer()
                    iconRowView
                }
            }
            .animation(.easeInOut, value: currentDay)
            .onAppear {
                sidePosition = UIScreen.main.bounds.width
            }
            if !reminders.isEmpty || !routines.isEmpty {
                grabberViews
            } //LOOK AT THIS ....................
        }
    }
    // MARK: - Computed Properties
    /// Filters repeated tasks to match the current day of the week and checks if `isDeleted` is `false`.
    // Computed property to filter tasks
//      private var filteredRoutines: [RoutineDataModel] {
//          let currentDayOfWeek = DayOfWeek.currentDayOfWeek()
//          return routines.filter { routine in
//              routine.forPredicate.contains(currentDayOfWeek) && !routine.isDeleted
//          }
//      }
    // MARK: - Subviews
    
    /// A row of icons with animated appearance.
    private var iconRowView: some View {
        HStack {
            ForEach(0..<animationStates.count, id: \.self) { index in
                imageView(for: index)
                if index < animationStates.count - 1 {
                    Spacer()
                }
            }
        }
        .padding(.horizontal)
        .onAppear { startAnimationSequence() }
    }
    
    /// Displays draggable grabber views for left and right interactions.
    private var grabberViews: some View {
        Group {
            if sidePosition != 0 {
                GrabberView()
                    .position(x: 20, y: UIScreen.main.bounds.height / 2)
                    .onTapGesture { resetSidePosition() }
                
                GrabberView()
                    .position(x: UIScreen.main.bounds.width - 20, y: UIScreen.main.bounds.height / 2)
                    .onTapGesture { resetSidePosition() }
            }
        }
    }
    
    /// Generates an image view for the icon row based on animation states.
    private func imageView(for index: Int) -> some View {
        let status: Status = index == 0 ? .checked : (index == 1 ? .xmark : .neutral)
        let (scale, offset, isVisible) = animationStates[index]
        
        return Group {
            if isVisible {
                Button {
                    withAnimation {
                        saveEasyStride(dayStatus: status)
                        sidePosition = UIScreen.main.bounds.width
                    }
                } label: {
                    ScalableImageView(
                        imageName: homeVModel.convert(dayStatus: status),
                        baseSize: UIDevice.current.userInterfaceIdiom == .phone ? 80 : 120,
                        sizeMultiplier: 1.5,
                        maxSize: UIDevice.current.userInterfaceIdiom == .phone ? 100 : 200
                    )
                    .scaleEffect(scale)
                    .shadowModifier(radius: 3, xy: 3)
                    .offset(y: offset)
                    .transition(.scale)
                    .foregroundStyle(settingVModel.returnStatusColor(dayStatus: status))
                }
            }
        }
        .foregroundColor(.white)
    }
    
    // MARK: - Actions
    
    /// Handles tapping on the status view.
    private func handleStatusTap() {
        withAnimation {
            resetAnimationStates()
            changeStatus()
        }
    }
    
    /// Resets the animation states for the icon row view.
    private func resetAnimationStates() {
        animationStates = Array(repeating: (3.0, -300, false), count: 3)
    }
    
    /// Saves an `EasyStride` item with the given status.
    private func saveEasyStride(dayStatus: Status) {
        guard let currentDay = currentDay.first else {
            createNewEasyStride(with: dayStatus)
            return
        }
        updateExistingEasyStride(currentDay, with: dayStatus)
    }
    
    /// Creates a new `EasyStride` entry with the given status.
    private func createNewEasyStride(with dayStatus: Status) {
        let currentDate = Date()
        let newItem = EasyStride(
            date: currentDate,
            dayOfMonth: Calendar.current.component(.day, from: currentDate),
            status: dayStatus,
            dateMarked: currentDate
        )
        modelContext.insert(newItem)
        saveContext()
        passUpCurrentDay = newItem
    }
    
    /// Updates an existing `EasyStride` entry with the given status.
    private func updateExistingEasyStride(_ existingDay: EasyStride, with dayStatus: Status) {
        existingDay.status = dayStatus
        passUpCurrentDay = existingDay
        saveContext()
    }
    
    /// Changes the status of the current day to `.none`.
    private func changeStatus() {
        withAnimation {
            currentDay.first?.status = Status.none
        }
        saveContext()
    }
    
    /// Resets the side position to zero, returning the content to its default location.
    private func resetSidePosition() {
        withAnimation(.spring()) {
            sidePosition = 0
            dragOffset = .zero
        }
    }
    
    /// Starts the animation sequence for the icon row.
    private func startAnimationSequence() {
        let delays: [Double] = [0.2, 0.4, 0.6]
        
        for index in delays.indices {
            DispatchQueue.main.asyncAfter(deadline: .now() + delays[index]) {
                withAnimation {
                    animationStates[index].visible = true
                }
                withAnimation(.easeIn(duration: 0.5)) {
                    animationStates[index].scale = 1.0
                    animationStates[index].offset = 0
                }
            }
        }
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

/// A draggable grabber view displayed at the edges of the screen.
///
/// This view displays a vertical stack of characters (e.g., "Tap") and is styled
/// with a translucent background. It's typically used for drag-and-drop interactions.
fileprivate struct GrabberView: View {
    /// The text displayed in the grabber view, shown vertically.
    let activityText = "Tap"
    
    var body: some View {
        VStack {
            // Display each character of `activityText` as a separate Text view.
            ForEach(Array(activityText), id: \.self) { text in
                Text(String(text))
            }
        }
        .frame(width: 35) // Fixed width for the grabber.
        .padding()
        .background(.ultraThinMaterial) // Use a translucent material for styling.
        .cornerRadius(10) // Rounded corners for aesthetics.
        .offset(y: -200) // Position adjustment for placement on the screen.
    }
}

/// A button to toggle the settings view.
///
/// Displays a button with a settings icon. When tapped, the `settings` binding
/// is toggled to show or hide the settings view.
fileprivate struct SettingIcon: View {
    /// Binding to control the visibility of the settings view.
    @Binding var settings: Bool
    
    var body: some View {
        Button {
            // Toggle the settings view when the button is tapped.
            settings.toggle()
        } label: {
            // Display the settings icon using a predefined HeaderIconView.
            HeaderIconView(iconName: AppConstants.IconNames.settings)
        }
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

/// A scalable image view for displaying the current status.
///
/// This view adapts its size based on the screen type (iPhone or iPad) and the position
/// of the view. It also applies shadow effects for enhanced visual appeal.
fileprivate struct AnswerStatus: View {
    /// The name of the image to display.
    let image: String
    
    /// The color to apply to the image.
    let color: Color
    
    /// The position of the view, affecting its size and placement.
    let sidePosition: CGFloat
    
    var body: some View {
        if UIDevice.current.userInterfaceIdiom == .phone {
            // iPhone layout: Smaller base and maximum sizes.
            ScalableImageView(
                imageName: image,
                baseSize: sidePosition == 0 ? 150 : 200,
                sizeMultiplier: 2.0,
                maxSize: sidePosition == 0 ? 200 : 250
            )
            .foregroundColor(color) // Apply the specified color.
            .shadowModifier(radius: 10, xy: 5) // Add a shadow for depth.
        } else {
            // iPad layout: Larger base and maximum sizes.
            ScalableImageView(
                imageName: image,
                baseSize: sidePosition == 0 ? 200 : 250,
                sizeMultiplier: 2.0,
                maxSize: sidePosition == 0 ? 250 : 300
            )
            .foregroundColor(color) // Apply the specified color.
            .shadowModifier(radius: 10, xy: 5) // Add a shadow for depth.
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

