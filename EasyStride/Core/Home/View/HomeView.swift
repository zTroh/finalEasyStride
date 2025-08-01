import SwiftUI
import SwiftData
import Shimmer
//import Lottie

// MARK: - HomeView

/// The main view of the application.
///
/// - Displays a background with a header and main content.
/// - Manages navigation to other views such as the `InspectorView`.
struct HomeView: View {
    // MARK: - State Objects
    @Environment(\.modelContext) private var modelContext
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(MainViewModel.self)  private var mainVModel: MainViewModel
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    /// Indicates whether the settings view is currently being shown.
    @State private var showSettingsView = false
    @State private var sidePosition: CGFloat = 0
    @State private var dragOffset: CGSize = .zero
    @State private var animationDirection: Edge = .leading
    @State private var showTaskViewSheet = false
    /// Array to track animation states for scaling, offsetting, and visibility.
    @State private var animationStates: [(scale: CGFloat, offset: CGFloat, visible: Bool)] = Array(repeating: (3.0, -300, false), count: 3)
    // MARK: - Body
    
    /// The main body of the `HomeView`.
    ///
    /// - Combines a background, main content, and navigation to the inspector sheet.
    /// - Monitors application lifecycle events such as entering the background or becoming active.
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient or animation
                if shouldShowDarkBackground {
                    BackgroundColor()
                }

                // Main content stack
                VStack(spacing: 0) {
                        mainContent
                        .padding(.top)
                    HomescreenMainContentView(animationStates: $animationStates,dragOffset: $dragOffset, sidePosition: $sidePosition
                    )
                    
                }
                .padding(.bottom)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .onChange(of: mainVModel.dayStatus) { oldValue, newValue in
                    if let newValue = newValue {
                        animationDirection = getAnimationDirection(for: newValue.status ?? Status.none)
                    } else {
                        animationDirection = .leading
                    }
                }
                .sheet(isPresented: $showTaskViewSheet) {
                    //            SectionTaskView()
                    TodayTasksView()
                }
                // Enforce dark mode for the view
                .preferredColorScheme(.light)
            }
            .gesture(dragGesture)
            
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                getUserDefaultMessages()
                cleanUpOldEasyStride()
                cleanUpOldActivityTasks()
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    NavigationLink(destination: SettingsView()) {
                        HeaderIconView(iconName: AppConstants.IconNames.settings, color: settingVModel.selectedAccentColor)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        withAnimation {
                            if settingVModel.inAppHaptics {
                                triggerVibration(for: .impactOccurred)
                            }
                            showTaskViewSheet.toggle()
                        }
                    } label: {
                        // Icon representation of the button.
                        HeaderIconView(iconName: AppConstants.IconNames.pluscircle, color: settingVModel.selectedAccentColor)
                    }
                }
            }
        }
    }
}

// MARK: - Subviews & Helpers

/// Extension for `HomeView` to organize subviews and helper methods.
extension HomeView {

    // MARK: - Gesture
    /// Handles drag gestures to update position.
    private var dragGesture: some Gesture {
        DragGesture()
            .onEnded { gesture in
                withAnimation(.spring()) {
                    if abs(gesture.translation.width) > 50  {
                        sidePosition = 0
                        dragOffset = .zero
                    }
                }
            }
    }
    var shouldShowDarkBackground: Bool {
        if settingVModel.selectedBackgroundColor == .system {
            return colorScheme == .dark
        } else {
            return settingVModel.backgroundColor() == .dark
        }
    }

    // MARK: - Fetch User Default Messages in Background
    /// Fetches or generates default messages for the current date.
    /// Also deletes soft-deleted SwiftData items once per day in the background.
    private func getUserDefaultMessages() {
        DispatchQueue.global(qos: .background).async {
            let userDefaults = UserDefaults.standard
            let currentDate = Date()
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: currentDate)

            // ✅ Skip message regeneration if already done today
            if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
               calendar.isDate(lastSavedDate, inSameDayAs: currentDate) {
                return
            }

            // ✅ Generate fresh motivational messages
            let newAccomplishedGoalMessages = AppConstants.AppMessage.accomplishedGoalMessages.randomElement() ?? "Keep pushing towards your goals!"
            let newIncompleteGoalMessages = AppConstants.AppMessage.incompleteGoalMessages.randomElement() ?? "Don't give up, tomorrow is another chance!"
            let newPartiallyAccomplishedMessages = AppConstants.AppMessage.partiallyAccomplishedMessages.randomElement() ?? "You're making progress, keep it up!"
            let newHeaderMessage = AppConstants.AppMessage.headerMessage.randomElement() ?? "Stay focused and keep striving!"

            // ✅ Push updates to main thread
            DispatchQueue.main.async {
                self.mainVModel.accomplishedGoalMessages = newAccomplishedGoalMessages
                self.mainVModel.incompleteGoalMessages = newIncompleteGoalMessages
                self.mainVModel.partiallyAccomplishedMessages = newPartiallyAccomplishedMessages
                self.mainVModel.headerMessage = newHeaderMessage
            }

            // ✅ Save new messages to UserDefaults
            userDefaults.set(currentDate, forKey: AppConstants.UserDefault.AppStorage.currentDate)
            userDefaults.set(newAccomplishedGoalMessages, forKey: AppConstants.UserDefault.AppStorage.accomplishedGoalMessages)
            userDefaults.set(newIncompleteGoalMessages, forKey: AppConstants.UserDefault.AppStorage.incompleteGoalMessages)
            userDefaults.set(newPartiallyAccomplishedMessages, forKey: AppConstants.UserDefault.AppStorage.partiallyAccomplishedMessages)
            userDefaults.set(newHeaderMessage, forKey: AppConstants.UserDefault.AppStorage.headerMessage)
            userDefaults.synchronize()

            // ✅ Perform soft-deletion cleanup only once per day
            let lastCleanupKey = "lastSoftDeleteCleanupDate"
            if let lastCleanupDate = userDefaults.object(forKey: lastCleanupKey) as? Date,
               calendar.isDate(lastCleanupDate, inSameDayAs: today) {
                return // Already cleaned up today
            }

            DispatchQueue.main.async {
                do {
                    try deleteSoftDeletedActivityTasks(context: self.modelContext)
                    try deleteSoftDeletedRoutines(context: self.modelContext)
                    try deleteSoftDeletedCategories(context: self.modelContext)

                    try self.modelContext.save()
                    userDefaults.set(today, forKey: lastCleanupKey)
                    print("✅ Soft-deleted items cleaned up.")
                } catch {
                    print("❌ Failed to delete old items: \(error.localizedDescription)")
                }
            }


        }
    }
    
    private func deleteSoftDeletedActivityTasks(context: ModelContext) throws {
        let descriptor = FetchDescriptor<ActivityTaskModel>(
            predicate: #Predicate<ActivityTaskModel> { $0.isDeletedString == "isDeleted" }
        )
        let items = try context.fetch(descriptor)
        items.forEach { context.delete($0) }
    }

    private func deleteSoftDeletedRoutines(context: ModelContext) throws {
        let descriptor = FetchDescriptor<RoutineDataModel>(
            predicate: #Predicate<RoutineDataModel> { $0.isDeletedString == "isDeleted" }
        )
        let items = try context.fetch(descriptor)
        items.forEach { context.delete($0) }
    }

    private func deleteSoftDeletedCategories(context: ModelContext) throws {
        let descriptor = FetchDescriptor<CategoryModel>(
            predicate: #Predicate<CategoryModel> { $0.isDeletedString == "isDeleted"}
        )
        let items = try context.fetch(descriptor)
        items.forEach { context.delete($0) }
    }
    
    /// Asynchronously deletes EasyStride entries where stateString == "None" (i.e., unused or irrelevant)
    private func cleanUpOldEasyStride() {
        // 🚀 Offload the fetch and deletion logic to a background thread
        DispatchQueue.global(qos: .background).async {
            
            // 1️⃣ Build a FetchDescriptor to find all EasyStride items with stateString == "None"
            let fetchDescriptor = FetchDescriptor<EasyStride>(
                predicate: #Predicate { $0.stateString == "None" }
            )

            // 2️⃣ Dispatch back to the main thread to perform the deletion (required by SwiftData for safety)
            DispatchQueue.main.async {
                do {
                    // 📦 Fetch matching EasyStride items
                    let items = try self.modelContext.fetch(fetchDescriptor)

                    // 🗑 Delete each matching item
                    items.forEach { self.modelContext.delete($0) }

                    // 💾 Save the deletion changes to persist them
                    try self.modelContext.save()

                    print("🧹 Deleted \(items.count) EasyStride items with state == 'None'.")
                } catch {
                    // ⚠️ Catch and report any errors
                    print("❌ Failed to delete EasyStride records: \(error.localizedDescription)")
                }
            }
        }
    }

    
    
    /// Asynchronously deletes ActivityTaskModel entries that are marked as "unused"
    /// (isCompleteString == true) and have a startDate that is earlier than today.
    private func cleanUpOldActivityTasks() {
        // 🚀 Run the fetch in the background to avoid blocking the UI
        DispatchQueue.global(qos: .background).async {
            // 📆 Get the start of today to compare against activity dates
            let today = Calendar.current.startOfDay(for: Date())

            // 1️⃣ Build a FetchDescriptor that filters:
            // - Activities where isCompleteString == true
            // - And the startDate is in the past (before today)
            let fetchDescriptor = FetchDescriptor<ActivityTaskModel>(
                predicate: #Predicate {
                    $0.isCompleteString == false && $0.startDate < today
                }
            )

            // 2️⃣ Return to the main thread to safely perform deletion in SwiftData
            DispatchQueue.main.async {
                do {
                    // 📦 Fetch the filtered activity tasks
                    let items = try self.modelContext.fetch(fetchDescriptor)

                    // 🗑 Delete each item from the model context
                    items.forEach { self.modelContext.delete($0) }

                    // 💾 Save changes to persist the deletion
                    try self.modelContext.save()

                    // 🧾 Log how many were deleted
                    print("🧹 Deleted \(items.count) old/unused ActivityTaskModel items.")
                } catch {
                    // ⚠️ Log any error encountered during the operation
                    print("❌ Failed to delete old ActivityTaskModel items: \(error.localizedDescription)")
                }
            }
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
        
        return HeaderMessage(message: message, color: .white)
//            .shimmering()
            .transition(transition)
            .padding(AppConstants.Padding.small)
            .background(.black)
            .overlay(
                RoundedRectangle(cornerRadius: AppConstants.Sizes.cornerRadius)
                    .stroke(Color.white.opacity(0.15), lineWidth: 0)
            )
            .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 4)
            .cornerRadius(20)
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
/// Preview for the HomeView, showcasing the integration of dependent environments.
#Preview {
//    let container = PreviewContainer.withSampleData()
//    let context = container.mainContext
//
//    // Sample fetch from in-memory context
//    let reminders = (try? context.fetch(FetchDescriptor<ReminderDataModel>())) ?? []
//    let routines = (try? context.fetch(FetchDescriptor<RoutineDataModel>())) ?? []
//    let currentDay = (try? context.fetch(FetchDescriptor<EasyStride>())) ?? []

    HomeView()
        .environment(SettingViewModel()) // Inject the settings environment.
        .environment(HistoryViewModel()) // Inject the history environment.
//        .modelContainer(container)
}

