import SwiftUI
import SwiftData
// MARK: - HomeView
/// The main view of the application.
///
/// - Displays a background with a header and main content.
/// - Manages navigation to other views such as the `InspectorView`.
struct HomeView: View {
    // MARK: - Environment Objects
    @Environment(SettingViewModel.self) private var settingVModel
    @Environment(MainViewModel.self) private var mainVModel
    @Environment(HistoryViewModel.self) private var historyVModel
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    // MARK: - State
    @State private var showSettingsView = false
    @State private var showTaskViewSheet = false
    @State private var sidePosition: CGFloat = 0
    @State private var dragOffset: CGSize = .zero
    @State private var animationDirection: Edge = .leading
    @State private var animationStates: [(scale: CGFloat, offset: CGFloat, visible: Bool)] = Array(repeating: (3.0, -300, false), count: 3)
    
    // MARK: - Body
    /// The main body of the `HomeView`.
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
                    HomescreenMainContentView(mainVModel: mainVModel, settingVModel: settingVModel, historyVModel: historyVModel, animationStates: $animationStates,dragOffset: $dragOffset, sidePosition: $sidePosition, colorScheme: colorScheme, modelContext: modelContext)
                    
                } // END OF MAIN CONTENT VSTACK
                .padding(.bottom)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .onChange(of: mainVModel.dayStatus) { _, newValue in
                    animationDirection = getAnimationDirection(for: newValue?.status ?? Status.none)
                }
                .sheet(isPresented: $showTaskViewSheet) {
                    TodayTasksView(mainVModel: mainVModel, settingVModel: settingVModel, historyVModel: historyVModel, colorScheme: colorScheme, modelContext: modelContext)
                }
            } // END OF CONTAINER ZSTACK
            .gesture(dragGesture)
            .sheet(isPresented: $showSettingsView){
                SettingsView()
            }
            .onChange(of: scenePhase) { _, newPhase in
                guard newPhase == .active else { return } // ✅ Exit early for non-active phases
                
                Task(priority: .background) {
                    print("🌅 App became active — starting background sync... HomeView")
                    
                    let bgManager = BackgroundManger(modelContainer: modelContext.container)
                    
                    // 🔄 Cleanup tasks
                    await bgManager.cleanUpOldActivityTasks()
                    await bgManager.cleanUpOldEasyStride()
                    
                    // 🧠 Fetch default messages
                    let (accomplished, incomplete, partial, header) = await bgManager.fetchDefaultMessages()
                    
                    await MainActor.run {
                        if !accomplished.isEmpty {
                            mainVModel.accomplishedGoalMessages = accomplished
                        }
                        if !incomplete.isEmpty {
                            mainVModel.incompleteGoalMessages = incomplete
                        }
                        if !partial.isEmpty {
                            mainVModel.partiallyAccomplishedMessages = partial
                        }
                        if !header.isEmpty {
                            mainVModel.headerMessage = header
                        }
                    }
                    
                    print("✅ Background sync completed. HomeView")
                }
            }
            
            
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HapticToolbarButton(iconView: {
                        HeaderIconView(
                            iconName: AppConstants.IconNames.settings,
                            color: settingVModel.selectedAccentColor
                        )
                    }) {
                        showSettingsView.toggle()
                    }
                } // END OF TOOLBARITEM
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    HapticToolbarButton(iconView: {
                        HeaderIconView(
                            iconName: AppConstants.IconNames.pluscircle,
                            color: settingVModel.selectedAccentColor
                        )
                    }) {
                        showTaskViewSheet.toggle()
                    }
                } // END OF TOOLBARITEM
            } // END OF TOOLBAR CONTAINER
        } // END OF NAVIGATIONSTACK
    } // END OF BODY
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
    // MARK: - Dynamic Background Style
    /// Determines whether the app should display a dark background.
    ///
    /// Logic:
    /// - If the user selected the "System" theme in settings:
    /// → Use the device's current color scheme to decide (dark mode = true).
    /// - If the user selected a specific theme manually:
    /// → Use the computed theme color and check if it's dark.
    var shouldShowDarkBackground: Bool {
        if settingVModel.selectedBackgroundColor == .system {
            return colorScheme == .dark
        } else {
            return settingVModel.backgroundColor() == .dark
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
        case .checked: return .leading
        case .xmark: return .trailing
        case .neutral: return .leading
        case .none: return .trailing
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

fileprivate struct HapticToolbarButton<Content: View>: View {
    @Environment(SettingViewModel.self) private var settingVModel
    
    let iconView: () -> Content
    let action: () -> Void
    
    var body: some View {
        Button {
            withAnimation {
                if settingVModel.inAppHaptics {
                    triggerVibration(for: .impactOccurred)
                }
                action()
            }
        } label: {
            iconView()
        }
    }
}

/// Preview for the HomeView, showcasing the integration of dependent environments.
#Preview {
    // Create a mock in-memory model container
    let container = try! ModelContainer(
        for: ActivityTaskModel.self, EasyStride.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    HomeView()
        .environment(SettingViewModel()) // Inject the settings environment.
        .environment(HistoryViewModel()) // Inject the history environment.
        .environment(MainViewModel()) // Inject the mainView environment.
    //        .modelContainer(container)
}

