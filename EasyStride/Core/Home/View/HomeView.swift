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

	// MARK: - Derived Colors (no UI change, avoids recomputation)
	private var isDarkBackgroundResolved: Bool {
		if settingVModel.selectedBackgroundColor == .system {
			return colorScheme == .dark
		} else {
			return settingVModel.backgroundColor() == .dark
		}
	}

	private var resolvedHeaderTextColor: Color { isDarkBackgroundResolved ? .white : .black }

	private var progressBar: CGFloat {
			let total = mainVModel.activities?.count ?? 0
			guard total > 0 else { return 0 }
			let completed = mainVModel.filterForCompletedActivities.count
			return min(1, max(0, CGFloat(completed) / CGFloat(total)))

	}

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
											showTaskViewSheet = true
										}
									} else {
										// No easy day or status is .none -> open sheet directly
										showTaskViewSheet = true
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
			}
			.onDisappear {
				mainVModel.playConfitte = .playing(.fromProgress(0, toProgress: 0, loopMode: .autoReverse))
				expanded = false
			}
			.onChange(of: scenePhase) { _, newPhase in
				guard newPhase == .active else { return } // ✅ Exit early for non-active phases
				updateBackgroundData()
			}
			.toolbar {
				ToolbarItem(placement: .navigationBarTrailing) {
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
					} else {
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
					}
				} // END OF TOOLBARITEM

				if #unavailable(iOS 26.0)  {

					if let easyday = mainVModel.dayStatus, easyday.status != Status.none {
						ToolbarItem(placement: .navigationBarTrailing) {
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
				}
				if #unavailable(iOS 26.0) {
					ToolbarItem(placement: .navigationBarTrailing) {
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
	print("is working from home")
	// ✅ Skip message regeneration if already done today
	if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
	   calendar.isDate(lastSavedDate, inSameDayAs: currentDate) {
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
			let bgManager = BackgroundManger(
				modelContainer: modelContext.container
			)
			await bgManager.synchronizeActivityTasks(weekStart: settingVModel.weekStart)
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
				.padding(AppConstants.Padding.small)
				.animation(.easeInOut, value: mainVModel.dayStatus?.status)
				.padding(AppConstants.Padding.small)
				.background(
					GeometryReader { proxy in
						EnhancedLiquidBackgroundView(
							progress: progressBar, color: settingVModel.selectedAccentColor)
						.cornerRadius(AppConstants.Sizes.cornerRadius)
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
			.padding(AppConstants.Padding.small)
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


struct EnhancedLiquidBackgroundView: View {
	var progress: CGFloat // 0.0 → 1.0

	@State private var phase1: CGFloat = 0
	@State private var phase2: CGFloat = .pi / 2
	@State private var shimmerPhase: CGFloat = 0
	var color: Color
	@State private var bubbleOffsets: [CGFloat] = (0..<12).map { _ in CGFloat.random(in: 0...1) }

	var body: some View {
		GeometryReader { geo in
			ZStack {
				// Two subtle waves (shallower amplitude)
				WaveShape(progress: progress, phase: phase1, amplitude: 8)
					.fill(LinearGradient(
						colors: [color.opacity(0.7), color.opacity(0.6)],
						startPoint: .top,
						endPoint: .bottom
					))
					.opacity(0.75)
					.blendMode(.plusLighter)

				WaveShape(progress: progress, phase: phase2, amplitude: 4)
					.fill(LinearGradient(
						colors: [color.opacity(0.5), color.opacity(0.4)],
						startPoint: .top,
						endPoint: .bottom
					))
					.opacity(0.55)
					.blendMode(.screen)

				// Rising bubbles
				ForEach(0..<bubbleOffsets.count, id: \.self) { index in
					Circle()
						.fill(color.opacity(0.18))
						.frame(width: CGFloat.random(in: 5...14),
							   height: CGFloat.random(in: 5...14))
						.offset(
							x: CGFloat.random(in: -geo.size.width/2...geo.size.width/2),
							y: geo.size.height * (1 - bubbleOffsets[index])
						)
						.animation(
							.easeInOut(duration: Double.random(in: bubbleSpeed(for: progress)))
								.repeatForever(autoreverses: false),
							value: bubbleOffsets[index]
						)
				}

				// Light refraction halo
				Circle()
					.fill(
						RadialGradient(
							colors: [.white.opacity(0.18), .clear],
							center: .center,
							startRadius: 0,
							endRadius: 400
						)
					)
					.scaleEffect(1.5)
					.blendMode(.softLight)
					.opacity(0.45)
			}
			.onAppear {
				// Smooth looping motion
				withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
					phase1 -= .pi * 2
				}
				withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
					phase2 += .pi * 2
				}
				resetBubbles()
			}
		}
	}

	// MARK: - Dynamic Color and Behavior

	private func backgroundColors(for progress: CGFloat) -> [Color] {
		let start = Color(red: 0.25 + Double(progress) * 0.4,
						  green: 0.0,
						  blue: 0.2 + Double(progress) * 0.4)
		let end = Color(red: 0.1,
						green: 0.1 + Double(progress) * 0.3,
						blue: 0.35 + Double(progress) * 0.5)
		return [start, end]
	}

	private func waveColor1(for progress: CGFloat) -> Color {
		Color(
			red: 0.2 + Double(progress) * 0.6,
			green: 0.5 + Double(progress) * 0.3,
			blue: 0.9 - Double(progress) * 0.4
		)
	}

	private func waveColor2(for progress: CGFloat) -> Color {
		Color(
			red: 0.15 + Double(progress) * 0.4,
			green: 0.6,
			blue: 1.0 - Double(progress) * 0.5
		)
	}

	private func bubbleSpeed(for progress: CGFloat) -> ClosedRange<Double> {
		let base = 6.5 - Double(progress) * 3.0
		return (base...base + 2.0)
	}

	private func resetBubbles() {
		bubbleOffsets = bubbleOffsets.map { _ in CGFloat.random(in: 0...1) }
		withAnimation(.easeInOut(duration: 7).repeatForever(autoreverses: false)) {
			bubbleOffsets = bubbleOffsets.map { _ in CGFloat.random(in: 0...1) }
		}
	}
}

// MARK: - Wave Shape

struct WaveShape: Shape {
	var progress: CGFloat
	var phase: CGFloat
	var amplitude: CGFloat

	func path(in rect: CGRect) -> Path {
		var path = Path()
		let width = rect.width
		let height = rect.height
		let baseline = height * (1 - progress)

		path.move(to: CGPoint(x: 0, y: baseline))
		for x in stride(from: 0, through: width, by: 1) {
			let relativeX = x / width
			let sine = sin(relativeX * .pi * 2 + phase)
			let y = baseline + sine * amplitude
			path.addLine(to: CGPoint(x: x, y: y))
		}
		path.addLine(to: CGPoint(x: width, y: height))
		path.addLine(to: CGPoint(x: 0, y: height))
		path.closeSubpath()
		return path
	}

	var animatableData: CGFloat {
		get { phase }
		set { phase = newValue }
	}
}
