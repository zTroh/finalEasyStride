import SwiftUI
import SwiftData
// MARK: - HomeView
/// The main view of the application.
/// - Displays a background with a header and main content.
/// - Manages navigation to other views such as the `InspectorView`


struct HomeView: View {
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
	@State private var progress: CGFloat = 0.0
	@State private var alert: AppAlert?
	@State private var glowBorderTrigger: Int = 0

	// MARK: - Derived Colors (no UI change, avoids recomputation)
	private var isDarkBackgroundResolved: Bool {
		if settingVModel.selectedBackgroundColor == .system {
			return colorScheme == .dark
		} else {
			return settingVModel.backgroundColor() == .dark
		}
	}

	private var resolvedHeaderTextColor: Color { isDarkBackgroundResolved ? .white : .black }
	//
	//	private var progressBar: CGFloat {
	//			let total = mainVModel.activities?.count ?? 0
	//			guard total > 0 else { return 0 }
	//			let completed = mainVModel.filterForCompletedActivities.count
	//			return min(1, max(0, CGFloat(completed) / CGFloat(total)))
	//
	//	}

	// MARK: - Body
	/// The main body of the `HomeView`.
	/// - Combines a background, main content, and navigation to the inspector sheet.
	/// - Monitors application lifecycle events such as entering the background or becoming active.

	var showTwoButtonIcon: Bool {
		if let day = mainVModel.dayStatus, let status = day.status {
			return status != .none && !expanded
		}
		return false
	}

	var body: some View {
		NavigationStack {
			ZStack(alignment: .top) {
				Group {
					// Background gradient or animation
					if settingVModel.changeBackgroundColorOnSwipe {
						Color(settingVModel.backgroundColorf)

					} else {
						if shouldShowDarkBackground {
							BackgroundColor()
						} else {
							Color.white
						}
					}

				}
				.ignoresSafeArea()

				HomescreenMainContentView(
					mainVModel: mainVModel,
					settingVModel: settingVModel,
					historyVModel: historyVModel,
					animationStates: $animationStates,
					dragOffset: $dragOffset,
					sidePosition: $sidePosition,
					showTaskViewSheet: $showTaskViewSheet,
					expanded: $expanded,
					colorScheme: colorScheme,
					modelContext: modelContext
				)
				.safeAreaPadding(.top, headerHeight + 25)
				// Main content stack

				mainContent
					.padding(.horizontal)
					.padding(.top, AppConstants.Padding.small)
					.onChange(of: mainVModel.dayStatus) { _, newValue in
						animationDirection = getAnimationDirection(for: newValue?.status ?? Status.none)
					}
					.sheet(isPresented: $showTaskViewSheet, onDismiss: {
						mainVModel.fetchCurrentDayActivity(modelContext: modelContext)
						if let easyDay = mainVModel.dayStatus, let status = easyDay.status, status != .none {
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
			.overlay(
				alignment: .bottomTrailing,
				content: {
					if #available(iOS 26.0, *) {
						GlassEffectContainer(spacing: AppConstants.Spacing.small) {
							VStack(spacing: 0) {

								if let easyday = mainVModel.dayStatus,
								   easyday.status != Status.none,
								   expanded {
									HeaderIconView(
										iconName: AppConstants.IconNames.edit,
										color: settingVModel.selectedAccentColor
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

								CreateAllActivitiesViewHome(settingVModel: settingVModel, color: settingVModel.selectedAccentColor, showSecondButton: showTwoButtonIcon, action: {
									if let easyday = mainVModel.dayStatus, easyday.status != Status.none {
										// If header is not shown yet, show it; otherwise open the sheet
										if !expanded {
											withAnimation { expanded = true }
										} else {
											withAnimation {
												showTaskViewSheet = true
											}
										}
									} else {
										// No easy day or status is .none -> open sheet directly
										withAnimation {
											showTaskViewSheet = true
										}
									}
								})
								.padding()
								.glassEffectID(
									"CreateAllActivitiesView",
									in: glassNamespace
								)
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
				mainVModel.fetchCurrentDayActivity(modelContext: modelContext)
				mainVModel.playConfettiIfNeeded()
				updateBackgroundData()
				glowBorderTrigger += 1 // Trigger glow animation restart
			}
			.onDisappear {
				mainVModel.playConfitte = .playing(.fromProgress(0, toProgress: 0, loopMode: .autoReverse))
				expanded = false
			}
			.onChange(of: scenePhase) { _, newPhase in
				guard newPhase == .active else { return } // ✅ Exit early for non-active phases
				updateBackgroundData()
				glowBorderTrigger += 1 // Trigger glow animation restart when app becomes active
			}
			.toolbar {
				ToolbarItem(placement: .topBarTrailing) {
					if #available(iOS 26.0, *) {
						HapticToolbarButton(inAppHaptics: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor, iconView: {
							HeaderIconView(
								iconName: AppConstants.IconNames.settings,
								color: settingVModel.selectedAccentColor)
						}) {
							MainActor.assumeIsolated { // ensure main-actor mutation in Sendable closure
								showSettingsView.toggle()
							}
						}
					}
				} // END OF TOOLBARITEM

				if #unavailable(iOS 26.0)  {
					ToolbarItem(placement: .topBarLeading) {
						HapticToolbarButton(inAppHaptics: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor, iconView: {
							HeaderIconView(
								iconName: AppConstants.IconNames.settings,
								color: settingVModel.selectedAccentColor,
								showsBackground: false)
						}) {
							MainActor.assumeIsolated {
								showSettingsView.toggle()
							}
						}
					} // END OF TOOLBARITEM

					if let easyday = mainVModel.dayStatus, easyday.status != Status.none {
						ToolbarItem(placement: .topBarTrailing) {
							HapticToolbarButton(inAppHaptics: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor, iconView: {
								HeaderIconView(
									iconName: AppConstants.IconNames.edit,
									color: settingVModel.selectedAccentColor,
									showsBackground: false)
							}) {
								MainActor.assumeIsolated {
									changeDayStatus()
								}
							}
						}
					}
					ToolbarItem(placement: .topBarTrailing) {
						HapticToolbarButton(inAppHaptics: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor, iconView: {
							HeaderIconView(
								iconName: AppConstants.IconNames.CreateActivitePlusIcon,
								color: settingVModel.selectedAccentColor,
								showsBackground: false)
						}) {
							MainActor.assumeIsolated {
								showTaskViewSheet.toggle()
							}
						}
					} // END OF TOOLBARITEM
				}
			} // END OF TOOLBAR CONTAINER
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

	func updateBackgroundData() {
		let userDefaults = UserDefaults.standard
		let currentDate = Date()
		let calendar = Calendar.current
		// ✅ Skip message regeneration if already done today
		if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
		   calendar.isDate(lastSavedDate, inSameDayAs: currentDate) {
			print("TNIS IS COMIMG FROM THE HOME SCREEN BUT NOT THE SAME DAY")
			return
		}
		Task(priority: .background) {

			let bgManager = BackgroundManger(modelContainer: modelContext.container)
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
				mainVModel.playConfettiIfNeeded()
				mainVModel.fetchCurrentDayActivity(modelContext: modelContext)
			}
		}
	}

	private func changeDayStatus() {
		let userDefaults = UserDefaults.standard
		let currentDate = Date()
		let calendar = Calendar.current

		// ✅ Skip message regeneration if already done today
		if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
		   calendar.isDate(lastSavedDate, inSameDayAs: currentDate) {
			mainVModel.resetActivitiesStatus()
			mainVModel.clearStatus()
			resetAnimationStates()
			sidePosition = 0
			attemptSaveContext(context: modelContext) { alert = $0 }
			return
		}

		Task {
			let bgManager = BackgroundManger( modelContainer: modelContext.container)
			await bgManager.synchronizeActivityTasks(weekStart: settingVModel.weekStart)
			await bgManager.createEasyStrideForNonComplatedTasks()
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
				// Refresh today's data so ViewModels reflect the new day
				mainVModel.fetchCurrentDayActivity(modelContext: modelContext)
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
			return HeaderMessage(message: message, color: getTextColor(for: settingVModel.selectedAccentColor))
				.transition(transition)

				.animation(.easeInOut, value: mainVModel.dayStatus?.status)
				.padding(AppConstants.Padding.small)
				.frame(maxWidth: .infinity)
				.background(
					GeometryReader { proxy in
						Color.clear
							.preference(key: HeightPreferenceKey.self, value: proxy.size.height)
					}
				)
				.glassEffect(
					.regular
						.tint(settingVModel.selectedAccentColor),
					in: RoundedRectangle(
						cornerRadius: AppConstants.Sizes.cornerRadius
					)
				)
				.background(MessageGlowBorder())
				.onPreferenceChange(HeightPreferenceKey.self) { newHeight in
					DispatchQueue.main.async {
						let newValue = ceil(newHeight) + 0.5
						if abs(headerHeight - newValue) > 0.5 {
							headerHeight = newValue
						}
					}
				}
				.id(message) // ensure re-measure when message text changes
		} else {
			return HeaderMessage(
				message: message,
				color: resolvedHeaderTextColor
			)
			.transition(transition)
			.frame(maxWidth: .infinity)
			.padding(AppConstants.Padding.small)
			.animation(.easeInOut, value: mainVModel.dayStatus?.status)
			.background(
				GeometryReader { proxy in
					settingVModel.selectedAccentColor
						.preference(key: HeightPreferenceKey.self, value: proxy.size.height)
				}
			)
			.cornerRadius(AppConstants.Sizes.cornerRadius)
			.onPreferenceChange(HeightPreferenceKey.self) { newHeight in
				DispatchQueue.main.async {
					let newValue = ceil(newHeight) + 0.5
					if abs(headerHeight - newValue) > 0.5 {
						headerHeight = newValue
					}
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

struct MessageGlowBorder: View {
	@State private var scale: CGFloat = 1.0
	@State private var colorShift: Double = 0
	@State private var active = true

	var body: some View {
		ZStack {
			if active {
				RoundedRectangle(cornerRadius: AppConstants.Sizes.cornerRadius)
					.fill(
						AngularGradient(
							gradient: Gradient(colors: glowColors),
							center: .center,
							angle: .degrees(colorShift)   // only color shifts, no rotation
						)
					)
					.blur(radius: 5)
					.scaleEffect(scale)
					.animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: scale)
					.animation(.linear(duration: 10).repeatForever(autoreverses: false), value: colorShift)
					.onAppear {
						start()
					}
			}
		}
	}

	// Soft atmospheric colors (matches Siri-ish look)
	private var glowColors: [Color] {
		[
			Color.yellow.opacity(0.8),
			Color.orange.opacity(0.8),
			Color.purple.opacity(0.8),
			Color.cyan.opacity(0.8),
			Color.green.opacity(0.8),
			Color.yellow.opacity(0.8)
		]
	}

	private func start() {
		scale = 1.04        // subtle breathing
		colorShift = 360    // slow, smooth color cycle
	}

	private func fadeOut() {
		DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
			withAnimation(.easeOut(duration: 1.5)) {
				active = false
			}
		}
	}
}
