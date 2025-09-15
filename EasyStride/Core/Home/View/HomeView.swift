import SwiftUI
import SwiftData
// MARK: - HomeView
/// The main view of the application.
///
/// - Displays a background with a header and main content.
/// - Manages navigation to other views such as the `InspectorView`.
struct HomeView: View {
    // MARK: - Query
    // SwiftData query to fetch current day's activities including spontaneous ones.
    @Query(filter: ActivityTaskModel.allCurrentActivityiesWithSpontaneous())
    private var activities: [ActivityTaskModel]
    @Query(filter: EasyStride.currentPredicate())
    private var easyDay: [EasyStride]


    // MARK: - Environment Objects
    @Environment(SettingViewModel.self) private var settingVModel
    @Environment(MainViewModel.self) private var mainVModel
    @Environment(HistoryViewModel.self) private var historyVModel
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    // MARK: - State
	@State private var expanded: Bool = false
    @State private var synchronizeDataOnAppLaunch = SynchronizeDataOnAppLaunch()
    @State private var showSettingsView = false
    @State private var showTaskViewSheet = false
    @State private var sidePosition: CGFloat = 0
    @State private var dragOffset: CGSize = .zero
    @State private var animationDirection: Edge = .leading
    @State private var animationStates: [(scale: CGFloat, offset: CGFloat, visible: Bool)] = Array(repeating: (3.0, -300, false), count: 3)
    @State private var headerHeight: CGFloat = 0
    @Namespace private var glassNamespace
    
    @State private var alert: AppAlert?
    // MARK: - Body
    /// The main body of the `HomeView`.
    /// - Combines a background, main content, and navigation to the inspector sheet.
    /// - Monitors application lifecycle events such as entering the background or becoming active.
    
    // MARK: - Activity Status Utilities
    var currentActiveActivities: [ActivityTaskModel] { activities.filter { !$0.regular } }
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                // Background gradient or animation
				if settingVModel.changeBackgroundColorOnSwipe {
					Color(settingVModel.backgroundColorf)
						.ignoresSafeArea()
				} else {
					if shouldShowDarkBackground {
						BackgroundColor()
					}
				}

                    HomescreenMainContentView(
                        mainVModel: mainVModel,
                        settingVModel: settingVModel,
                        historyVModel: historyVModel,
                        animationStates: $animationStates,
                        dragOffset: $dragOffset,
                        sidePosition: $sidePosition,
                        showTaskViewSheet: $showTaskViewSheet, easyDay: easyDay.first, activities: activities,
                        colorScheme: colorScheme,
                        modelContext: modelContext
                    )
                    .safeAreaPadding(.top, headerHeight + 25)
                // Main content stack
                    mainContent
                        .padding(.top)

                .onChange(of: mainVModel.dayStatus) { _, newValue in
                    animationDirection = getAnimationDirection(for: newValue?.status ?? Status.none)
                }
				.sheet(isPresented: $showTaskViewSheet, onDismiss: {

                    if let easyDay = easyDay.first, let status = easyDay.status, status != .none {
                        sidePosition = UIScreen.main.bounds.width
                        guard status != .checked && status != .xmark else { return }
                        withAnimation {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
                                    sidePosition = 0
                                    dragOffset = .zero
                                }
                            }
                        }
                    }
                }, content: {
                    if #available(iOS 26.0, *) {
                        TodayTasksView(mainVModel: mainVModel, settingVModel: settingVModel, historyVModel: historyVModel, colorScheme: colorScheme, modelContext: modelContext, autoOpenAddActivity: true)
							.onAppear {
								withAnimation {
									expanded = false

								}
							}
                            .navigationTransition(.zoom(sourceID: "taskGlassNamespace", in: glassNamespace))
                    } else {
                        TodayTasksView(mainVModel: mainVModel, settingVModel: settingVModel, historyVModel: historyVModel, colorScheme: colorScheme, modelContext: modelContext, autoOpenAddActivity: true)
                    }
                })



            } // END OF CONTAINER ZSTACK
            .overlay(alignment: .bottomTrailing, content: {
                if #available(iOS 26.0, *) {
					GlassEffectContainer(spacing: AppConstants.Spacing.small) {
						VStack(spacing: 0) {

							if let easyday = easyDay.first, easyday.status != Status.none,expanded {
								HeaderIconView(
									iconName: AppConstants.IconNames.edit,
									color: getTextColor(
										for: settingVModel.changeBackgroundColorOnSwipe ?
								  settingVModel.backgroundColorf : settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black)
								)
								.padding()
								.modifier(
									GlassEffectIfAvailableModifier(color: Color.clear)
								)
								.glassEffectID("changeDayStatus", in: glassNamespace)
								.glassEffectTransition(.matchedGeometry)
								.onTapGesture {
									withAnimation {
										changeDayStatus()
									}
								}
							}

							CreateAllActivitiesViewHome(settingVModel: settingVModel, color: settingVModel.selectedAccentColor, action: {
								if let easyday = easyDay.first, easyday.status != Status.none {
									// If header is not shown yet, show it; otherwise open the sheet
									if !expanded {
										withAnimation { expanded = true }
									} else {
										showTaskViewSheet = true
									}
								} else {
									// No easy day or status is .none -> open sheet directly
									showTaskViewSheet = true
								}
							})
							.padding()
							.glassEffectID("CreateAllActivitiesView", in: glassNamespace)
							.matchedTransitionSource(id: "taskGlassNamespace", in: glassNamespace)

						}
					}
                }

            })
            .gesture(dragGesture)
            .sheet(isPresented: $showSettingsView) {
				if #available(iOS 26.0, *) {
                    SettingsView()
                        .navigationTransition(.zoom(sourceID: "settingGlassNamespace", in: glassNamespace))
                } else {
                    SettingsView()
                }
            }
            .onAppear {
                mainVModel.playConfettiIfNeeded(activities: activities)
            }
            .onDisappear {
                mainVModel.playConfitte = .playing(.fromProgress(0, toProgress: 0, loopMode: .autoReverse))
				expanded = false
            }
            .onChange(of: scenePhase) { _, newPhase in
                guard newPhase == .active else { return } // ✅ Exit early for non-active phases
                mainVModel.playConfettiIfNeeded(activities: activities)
                Task(priority: .background) {
                    print("🌅 App became active — starting background sync... HomeView")
                    
                    let bgManager = BackgroundManger(modelContainer: modelContext.container)
                    
                    // 🔄 Cleanup tasks
                    await bgManager.cleanUpOldActivityTasks()
                    await bgManager.cleanUpOldEasyStride()
                    await bgManager.deduplicateTodayRoutineTasks()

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
					if #available(iOS 26.0, *) {
                        HapticToolbarButton(color: settingVModel.selectedAccentColor, iconView: {
                            HeaderIconView(
                                iconName: AppConstants.IconNames.settings,
                                color: settingVModel.selectedAccentColor)
                        }) {
                            showSettingsView.toggle()
                        }
                        .matchedTransitionSource(id: "settingGlassNamespace", in: glassNamespace)
                    } else {
                        HapticToolbarButton(color: settingVModel.selectedAccentColor, iconView: {
                            HeaderIconView(
                                iconName: AppConstants.IconNames.settings,
                                color: settingVModel.selectedAccentColor,
								backGround: false)
                        }) {
                            showSettingsView.toggle()
                        }
                    }
                } // END OF TOOLBARITEM
                
                if #unavailable(iOS 26.0)  {

                    if let easyday = easyDay.first, easyday.status != Status.none {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            HapticToolbarButton(color: settingVModel.selectedAccentColor, iconView: {
                                HeaderIconView(
                                    iconName: AppConstants.IconNames.edit,
                                    color: settingVModel.selectedAccentColor,
									backGround: false)
                            }) {
                                changeDayStatus()
                            }
                        }
                    }
                }
				if #unavailable(iOS 26.0) {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        HapticToolbarButton(color: settingVModel.selectedAccentColor, iconView: {
                            HeaderIconView(
                                iconName: AppConstants.IconNames.CreateActivitePlusIcon,
                                color: settingVModel.selectedAccentColor,
								backGround: false)
                        }) {
                            showTaskViewSheet.toggle()
                        }
                    } // END OF TOOLBARITEM
                }
            } // END OF TOOLBAR CONTAINER
            .toolbarBackground(.visible, for: .navigationBar)
			.toolbarBackground(
				settingVModel.changeBackgroundColorOnSwipe ? Color(settingVModel.backgroundColorf) : settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .clear : .white : settingVModel.backgroundColor() == .dark ? .clear : .white ,
				for: .navigationBar
			)
            .toolbarColorScheme(.dark, for: .navigationBar)
        } // END OF NAVIGATIONSTACK
        .overlay {
            CreateLottieView(playConfitte: Binding(
                get: { mainVModel.playConfitte },
                set: { mainVModel.playConfitte = $0 }
            ))
        }
    } // END OF BODY
}

// MARK: - Subviews & Helpers

/// Extension for `HomeView` to organize subviews and helper methods.
extension HomeView {
    /// Resets spontaneous activities to pending.
    private func resetTasksToPending() {
        currentActiveActivities.forEach {
            $0.isComplete = .pending
            $0.complationTime = nil
            $0.isCompleteString = false
        }
    }
    /// Sets current day's status to `.none`.
    private func clearStatus() {
        mainVModel.dayStatus?.status = Status.none
        mainVModel.dayStatus?.stateString = Status.none.rawValue
        easyDay.first?.status = Status.none
        easyDay.first?.stateString = Status.none.rawValue
        
    }
    //    /// Resets all animation icons to hidden state.
    private func resetAnimationStates() {
        animationStates = Array(repeating: (3.0, -300, false), count: 3)
    }
    
    // MARK: - Gesture
    /// Handles drag gestures to update position.
    private var dragGesture: some Gesture {
        DragGesture()
            .onEnded { gesture in
                withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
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

    private func changeDayStatus() {
        let userDefaults = UserDefaults.standard
        let currentDate = Date()
        let calendar = Calendar.current

        // ✅ Skip message regeneration if already done today
        if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
           calendar.isDate(lastSavedDate, inSameDayAs: currentDate) {
            resetTasksToPending()
            clearStatus()
            resetAnimationStates()
            sidePosition = 0
            attemptSaveContext(context: modelContext) { alert = $0 }
            return
        }
        Task(priority: .background) {
            let bgManager = BackgroundManger(modelContainer: modelContext.container)
            await bgManager
                .synchronizeActivityTasks(
                    weekStart: settingVModel.weekStart
                )
            let now = Date()

            let newDay = EasyStride(
                date: now,
                dayOfMonth: Calendar.current.component(.day, from: now),
                status: Status.none,
                dateMarked: now
            )
            await MainActor.run {
                mainVModel.dayStatus = newDay
                attemptSaveContext(
                    context: modelContext
                )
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
        
        
        if #available(iOS 26.0, *) {
            return HeaderMessage(message: message, color: settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black)
                .transition(transition)
                .padding(AppConstants.Padding.small)
                .id(mainVModel.dayStatus?.status) // Force a new view instance.
                .animation(.easeInOut, value: mainVModel.dayStatus?.status)
                .padding(AppConstants.Padding.small)
                .glassEffect(
                    .regular,
                    in: RoundedRectangle(
                        cornerRadius: AppConstants.Sizes.cornerRadius
                    )
                )
                .background(
                    GeometryReader { proxy in
                        Color.clear
                            .preference(key: HeightPreferenceKey.self, value: proxy.size.height)
                    }
                )
                .onPreferenceChange(HeightPreferenceKey.self) { newHeight in
                    // Set asynchronously to avoid layout feedback/timing issues
                    DispatchQueue.main.async {
                        headerHeight = ceil(newHeight) + 0.5
                    }
                }
                .id(message) // ensure re-measure when message text changes
        } else {
			return HeaderMessage(
				message: message,
				color: getTextColor(
					for: settingVModel.changeBackgroundColorOnSwipe ? settingVModel
						.backgroundColorf : settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black
				)
			)
                .transition(transition)
                .padding(AppConstants.Padding.small)
                .id(mainVModel.dayStatus?.status) // Force a new view instance.
                .animation(.easeInOut, value: mainVModel.dayStatus?.status)
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(AppConstants.Sizes.cornerRadius)
                .background(
                    GeometryReader { proxy in
                        Color.clear
                            .preference(key: HeightPreferenceKey.self, value: proxy.size.height)
                    }
                )
                .onPreferenceChange(HeightPreferenceKey.self) { newHeight in
                    DispatchQueue.main.async {
                        headerHeight = ceil(newHeight) + 0.5
                    }
                }
                .id(message) // ensure re-measure when message text changes
        }
        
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

private struct GlassEffectIfAvailable: ViewModifier {
    let color: Color
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular.tint(color).interactive())
        } else {
            content
        }
    }
}

/// Preview for the HomeView, showcasing the integration of dependent environments.
#Preview {
    let container = try! ModelContainer(for: ActivityTaskModel.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    
    
    HomeView()
        .environment(SettingViewModel()) // Inject the settings environment.
        .environment(
            HistoryViewModel(settingViewModel: SettingViewModel())
        ) // Inject the history environment.
        .environment(MainViewModel()) // Inject the mainView environment.
        .modelContainer(container)
}

// MARK: - Preference to pass measured height up the view tree
private struct HeightPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

