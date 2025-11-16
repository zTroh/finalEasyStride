//
//  DisplayRoutineCellView.swift
//  EasyStride
//
//  Created by Zlanny on 1/17/25.
//
import SwiftUI
import SwiftData

/// A reusable view that displays a single activity for today (either a reminder or routine).
/// It includes visual indicators, color-coded detail text, and a completion checkbox.
struct DisplayTodayActivityCellView: View {
	// MARK: - Input
	let activity: ActivityTaskModel
	let activities: [ActivityTaskModel]
	let currentDay: EasyStride?
	var enableVibration: Bool
	let weekStart: WeekStart
	let modelContext: ModelContext
	let colorScheme: ColorScheme
	let activityStrikethrough: Bool

	// MARK: - Dependencies
	@AppStorage(AppConstants.UserDefault.AppStorage.notificationsEnabled) var notificationsEnabled: Bool = true

	// MARK: - Bindings
	@Bindable var mainVModel: MainViewModel
	@Bindable var settingVModel: SettingViewModel
	@Binding var dragOffset: CGSize
	@Binding var sidePosition: CGFloat

	// MARK: - State
	//    @State private var checkBoxSize: CGSize = .zero
	@State private var alert: AppAlert?
	var body: some View {
		if #available(iOS 26.0, *) {
			VStack(alignment: .leading) {
				HStack(spacing: AppConstants.Spacing.small) {
					// Leading indicator to show whether this is a reminder or routine
					StatusIndicatorView(color: indicatorColor(
						activityType: activity.taskType ?? .today
					))
					// Activity title, note, and timing
					DisplayTodayActivityDetailView(
						title: activity.activityText,
						note: activity.notes,
						status: activity.isComplete,
						date: activity.startDate,
						time: activity.isComplete == .complete ? activity.complationTime : activity.startTime,
						color: noteColor(),
						activityStrikethrough: activityStrikethrough
					)

					// Completion checkbox
					CheckBoxIconView(iconName: activity.isComplete)
						.onTapGesture {
							withAnimation {
								if isSameDate(firstDate: activity.startDate), activity.taskType != .today {
									toggleCompletion()
								} else if !userDefaultsDateIsToday() {
									Task(priority: .background) {
										let bgManager = BackgroundManger(modelContainer: modelContext.container)
										await bgManager.synchronizeActivityTasks(weekStart: weekStart)
										await MainActor.run {
											mainVModel.fetchCurrentDayActivity(modelContext: modelContext)
										}
									}
								}
							}
						}
				} // END OF HSTACK
				if let counter = activity.counter, counter > 0 {
					Divider()
					HStack {
						let valueBinding = Binding<Int>(
							get: { activity.counterAmount ?? 0 },
							set: { newValue in
								// Clamp to allowed range 0...counter
								let clamped = min(max(newValue, 0), counter)
								activity.counterAmount = clamped
								attemptSaveContext(context: modelContext) { alert = $0 }
							}
						)
						HStack() {
							let amount = activity.counterAmount ?? 0
							ForEach(0..<counter, id: \.self) { index in
								let isActive = index < amount
								MainIconView(
									iconName: isActive ? AppConstants.IconNames.check : AppConstants.IconNames.xmark,
									color: isActive ? Color(AppConstants.Colors.checkStatusColor) : Color.gray
								)
								.animation(.easeInOut(duration: 0.2), value: amount)
							}
						}
						if activity.taskType != .today  {
							Stepper("", value: valueBinding, in: 0...counter)
								.onChange(of: valueBinding.wrappedValue) { oldValue, newValue in
									// Respond to counter changes if needed
									if isSameDate(firstDate: activity.startDate) {
										withAnimation {
											if activity.counterAmount == activity.counter {
												activity.isComplete = .complete
												activity.isCompleteString = activity.isComplete == .complete
												activity.complationTime = Date()
												removeNotification(for: activity.id)
											} else {
												activity.isComplete = .pending
												activity.isCompleteString = false
												activity.complationTime = nil
												removeNotification(for: activity.id)
												if notificationsEnabled  {
													scheduleNotification(
														for: activity,
														title: activity.taskType ?? .routine
													)
												}
											}
											updateOrCreateCurrentDay()
											attemptSaveContext(context: modelContext) { alert = $0 }
										}
									} else if !userDefaultsDateIsToday() {
										Task(priority: .background) {
											let bgManager = BackgroundManger(modelContainer: modelContext.container)
											await bgManager.synchronizeActivityTasks(weekStart: weekStart)
											await MainActor.run {
												mainVModel.fetchCurrentDayActivity(modelContext: modelContext)
											}
										}
									}
								}
						}

					}
					.frame(maxWidth: .infinity, alignment: .leading)
					.padding(AppConstants.Spacing.small)
					.background(Color.black.opacity(0.1))
					.cornerRadius(AppConstants.Sizes.cornerRadius)
				}
			}
			.padding(AppConstants.Spacing.small)
			.glassEffect(
				.regular
					.tint(settingVModel.taskTransparency ? Color.clear :
							resolvedColor(for: activity.colorHex)),
				in: RoundedRectangle(
					cornerRadius: AppConstants.Sizes.cornerRadius
				)
			)

		} else {
			VStack(alignment: .leading) {
				HStack(spacing: AppConstants.Spacing.small) {
					// Leading indicator to show whether this is a reminder or routine
					StatusIndicatorView(color: indicatorColor(
						activityType: activity.taskType ?? .today
					))
					// Activity title, note, and timing
					DisplayTodayActivityDetailView(
						title: activity.activityText,
						note: activity.notes,
						status: activity.isComplete,
						date: activity.startDate,
						time: activity.isComplete == .complete ? activity.complationTime : activity.startTime,
						color: noteColorNonGlass(),
						activityStrikethrough: activityStrikethrough
					)

					// Completion checkbox
					CheckBoxIconView(iconName: activity.isComplete)
						.onTapGesture {
							if isSameDate(firstDate: activity.startDate), activity.taskType != .today {
								toggleCompletion()
							} else if !userDefaultsDateIsToday() {
								Task(priority: .background) {
									let bgManager = BackgroundManger(modelContainer: modelContext.container)
									await bgManager.synchronizeActivityTasks(weekStart: weekStart)

								}
							}
						}
				} // END OF HSTACK
				if let counter = activity.counter, counter > 0  {
					Divider()
					HStack {
						let valueBinding = Binding<Int>(
							get: { activity.counterAmount ?? 0 },
							set: { newValue in
								// Clamp to allowed range 0...counter
								let clamped = min(max(newValue, 0), counter)
								activity.counterAmount = clamped
								attemptSaveContext(context: modelContext) { alert = $0 }
							}
						)
						HStack() {
							let amount = activity.counterAmount ?? 0
							ForEach(0..<counter, id: \.self) { index in
								let isActive = index < amount
								MainIconView(
									iconName: isActive ? AppConstants.IconNames.check : AppConstants.IconNames.xmark,
									color: isActive ? Color(AppConstants.Colors.checkStatusColor) : Color.gray
								)
								.animation(.easeInOut(duration: 0.2), value: amount)
							}
						}
						if activity.taskType != .today  {
							Stepper("", value: valueBinding, in: 0...counter)
								.onChange(of: valueBinding.wrappedValue) { oldValue, newValue in
									// Respond to counter changes if needed
									if isSameDate(firstDate: activity.startDate) {
										withAnimation {
											if activity.counterAmount == activity.counter {
												activity.isComplete = .complete
												activity.isCompleteString = activity.isComplete == .complete
												activity.complationTime = Date()
												removeNotification(for: activity.id)
											} else {
												activity.isComplete = .pending
												activity.isCompleteString = false
												activity.complationTime = nil
												removeNotification(for: activity.id)
												if notificationsEnabled  {
													scheduleNotification(
														for: activity,
														title: activity.taskType ?? .routine
													)
												}
											}
											updateOrCreateCurrentDay()
											attemptSaveContext(context: modelContext) { alert = $0 }
										}
									} else if !userDefaultsDateIsToday() {
										Task(priority: .background) {
											let bgManager = BackgroundManger(modelContainer: modelContext.container)
											await bgManager.synchronizeActivityTasks(weekStart: weekStart)
											await MainActor.run {
												mainVModel.fetchCurrentDayActivity(modelContext: modelContext)
											}
										}
									}
								}
						}

					}
					.frame(maxWidth: .infinity, alignment: .leading)
					.padding(AppConstants.Spacing.small)
					.background(Color.black.opacity(0.1))
					.cornerRadius(AppConstants.Sizes.cornerRadius)
				}
			} // ENF OF CONTAINER VSTACK
			.activityBackgroundWithOverlay(
				resolvedColor: resolvedColor(for: activity.colorHex),
				strokeColor: resolvedColor(for: activity.colorHex),
				opacity: settingVModel.taskTransparency ? AppConstants.OpacityTests.background : 9
			)
			.cornerRadius(AppConstants.Sizes.cornerRadius)
		}
	}

	// MARK: - Logic


	/// Toggles the completion state of the activity.
	private func toggleCompletion() {
		if enableVibration {
			triggerVibration(for: .impactOccurred)
		}
		activity.isComplete = (activity.isComplete == .complete) ? .pending : .complete
		activity.isCompleteString = activity.isComplete == .complete
		activity.counterAmount = (
			activity.isComplete == .complete
		) ? activity.counter : 0
		activity.complationTime = (activity.isComplete == .complete) ? Date() : nil
		if activity.isComplete == .complete {
			removeNotification(for: activity.id)
		} else if notificationsEnabled  {
			scheduleNotification(
				for: activity,
				title: activity.taskType ?? .routine
			)
		}
		updateOrCreateCurrentDay()
		attemptSaveContext(context: modelContext) { alert = $0 }
	}

	private func updateOrCreateCurrentDay() {
		guard let _ = currentDay?.date  else {
			createNewCurrentDay(activities: activities, modelContext: modelContext) { newEasyDay in
				mainVModel.dayStatus = newEasyDay
			}
			return
		}
		let status = evaluateCompletionStatus(for: activities)
		mainVModel.dayStatus?.status = status
		mainVModel.dayStatus?.stateString = status == .none ? "None" : status.rawValue.capitalized


		if mainVModel.dayStatus?.status == .checked {
			mainVModel.playConfitte = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))

			DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
				withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
					sidePosition = UIScreen.main.bounds.width
				}
			}
		} else if mainVModel.dayStatus?.status == .neutral {
			DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
				withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
					sidePosition = 0
					dragOffset = .zero
				}
			}
		}

	}
	private func noteColor() -> Color {
		let isSystem = settingVModel.selectedBackgroundColor == .system
		let isDark = isSystem ? (colorScheme == .dark) : (settingVModel.backgroundColor() == .dark)

		if settingVModel.taskTransparency {
			// Use the app's background color when not changing on swipe
			return isDark ? .white : .black

		} else {
			return getTextColor(for: resolvedColor(for: activity.colorHex))
		}

	}

	private func noteColorNonGlass() -> Color {
		return settingVModel.changeBackgroundColorOnSwipe ? getTextColor(for: settingVModel.backgroundColorf) : getTextColor(for: resolvedColor(for: activity.colorHex))
	}

}
#Preview {
	// Create a mock in-memory model container
	let container = try! ModelContainer(
		for: ActivityTaskModel.self, EasyStride.self,
		configurations: ModelConfiguration(isStoredInMemoryOnly: true)
	)
	// Create a mock EasyStride for the current day
	let mockDay = EasyStride(
		date: Date(),
		dayOfMonth: Calendar.current.component(.day, from: Date()),
		status: .neutral,
		dateMarked: Date()
	)

	// Create a sample ActivityTaskModel with mock data
	let mockActivity = ActivityTaskModel(
		id: UUID(),
		name: "Mock Task",
		colorHex: "#34C759",
		startDate: Date(),
		startTime: Date(),
		complationTime: nil,
		daysOfWeek: "2,3,4",
		taskType: .routine,
		notes: "This is a test note for preview",
		isComplete: .pending,
		isCompleteString: false,
		regular: false,
		endDate: nil,
		category: []
	)

	let mainVM = MainViewModel()

	DisplayTodayActivityCellView(
		activity: mockActivity,
		activities: [],
		currentDay: mockDay,
		enableVibration: false,
		weekStart: WeekStart.monday,
		modelContext: container.mainContext,
		colorScheme: ColorScheme.dark,
		activityStrikethrough: true,
		mainVModel: mainVM,
		settingVModel: 	SettingViewModel(),
		dragOffset: .constant(.zero),
		sidePosition: .constant(0)
	)
	.modelContainer(for: [ActivityTaskModel.self, EasyStride.self], inMemory: true)
	.environment(MainViewModel()) // Inject MainViewModel for preview
}

