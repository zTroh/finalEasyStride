import SwiftUI
import SwiftData
import Lottie
import UIKit

/// A view to display both repeated and reminder activities in a horizontally draggable scrollable layout.
struct DisplayBothRepeatAndReminderActivityView: View {
    // MARK: - Properties
    var settingVModel: SettingViewModel
    var colorScheme: ColorScheme
    var activities: [ActivityTaskModel]
    var currentDay: EasyStride?
    var modelContext: ModelContext
    // MARK: - Bindings
    @Bindable var historyVModel: HistoryViewModel
    @Bindable var mainVModel: MainViewModel
    @Binding var dragOffset: CGSize
    @Binding var sidePosition: CGFloat
    
    // MARK: - State
    @State private var isDragging = false
    @State private var isOffScreen = true // Tracks if the view should appear off-screen initially.

    private var filterOutCompleted: [ActivityTaskModel] {
        settingVModel.removeComplatedActivities
            ? activities.filter { !$0.isCompleteString }
            : activities
    }
    // MARK: - Body
    var body: some View {
        ZStack {
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: AppConstants.Spacing.small) {

					ForEach(Array(displayedActivities.enumerated()), id: \.element.id) { index, activity in
								TimelineActivityRow(
									activity: activity,
									isLast: index == displayedActivities.count - 1,
									settingVModel: settingVModel,
									colorScheme: colorScheme
								) {
									DisplayTodayActivityCellView(
										activity: activity,
										activities: activities,
										currentDay: currentDay,
										enableVibration: settingVModel.inAppHaptics,
										weekStart: settingVModel.weekStart,
										modelContext: modelContext,
										colorScheme: colorScheme,
										activityStrikethrough: settingVModel.activityStrikethrough,
										mainVModel: mainVModel,
										settingVModel: settingVModel,
										dragOffset: $dragOffset,
										sidePosition: $sidePosition
									)
								}
							}
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.clear)
                        .frame(height: 175)
                        
                } // END OF LAZY VSTACK
                .padding()
                .padding(.top)
                .animation(.bouncy(duration: 0.9), value: filterOutCompleted)
            } // END OF SCROLLVIEW
        } // END OF ZSTACK
        // Offset the view horizontally based on swipe state
        .offset(x: isOffScreen ? UIScreen.main.bounds.width : dragOffset.width + sidePosition)
        .gesture(dragGesture)
        .shadow(radius: isDragging ? 10 : 5)
        .onAppear(perform: evaluateOffScreenState)
        .onChange(of: activities.isEmpty) { _ , _ in
            withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
                isOffScreen = activities.isEmpty
            }
        }
    }

    // MARK: - Computed Properties

    private var taskTransparency: Bool {
		return settingVModel.taskTransparency
    }
	private var darkMode: Bool {
		let isSystem = settingVModel.selectedBackgroundColor == .system
		let isDark = isSystem ? (colorScheme == .dark) : (settingVModel.backgroundColor() == .dark)

		return isDark
	}

    // MARK: - Drag Gesture

    /// Gesture for horizontal dragging to swipe the view.
    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { gesture in
                withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
                if currentDay?.status != Status.none {
                    dragOffset = gesture.translation
                    isDragging = true
                }
            }
            }
            .onEnded { _ in
                withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
                    if abs(dragOffset.width) > 150 {
                        sidePosition = dragOffset.width > 0
                            ? UIScreen.main.bounds.width
                            : -UIScreen.main.bounds.width
                    } else {
                        sidePosition = 0
                    }
                    dragOffset = .zero
                    isDragging = false
                }
            }
    }

    // MARK: - Helpers

    /// Determines if the view should appear off-screen based on activity content.
    private func evaluateOffScreenState() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
            isOffScreen = activities.isEmpty
        }
    }

	private var displayedActivities: [ActivityTaskModel] {
		let base = settingVModel.removeComplatedActivities
			? activities.filter { !$0.isCompleteString }
			: activities

		return base.sorted { a, b in
			a.startTime < b.startTime
		}
	}
}

//private struct TimelineActivityRow<Content: View>: View {
//	let activity: ActivityTaskModel
//	let isLast: Bool
//	let content: () -> Content
//
//	var body: some View {
//		HStack(alignment: .top, spacing: AppConstants.Spacing.small) {
//
//			// LEFT: timeline column
//			VStack(spacing: 0) {
//				Text(timeText(from: activity.startTime))
//					.font(.caption)
//					.foregroundStyle(.secondary)
//					.frame(width: 64, alignment: .trailing)
//
//				ZStack {
//					Circle()
//						.strokeBorder(Color.primary.opacity(0.35), lineWidth: 3)
//						.frame(width: 20, height: 20)
//
//					Circle()
//						.fill(Color.primary.opacity(0.15))
//						.frame(width: 12, height: 12)
//				}
//
//				// Vertical connector line (not on last item)
//				if !isLast {
//					Rectangle()
//						.fill(Color.primary.opacity(0.25))
//						.frame(width: 3)
//						.frame(maxHeight: .infinity)
//						.padding(.top, 2)
//				}
//			}
//
//			// RIGHT: your existing cell
//			content()
//		}
//	}
//
//	// MARK: - Time formatting
//
//	// If startTime is Date:
//	private func timeText(from date: Date) -> String {
//		let f = DateFormatter()
//		f.timeStyle = .short
//		return f.string(from: date)
//	}
//
//	// If startTime is String, replace the function above with:
//	// private func timeText(from value: String) -> String { value }
//}

private struct TimelineActivityRow<Content: View>: View {
	let activity: ActivityTaskModel
	let isLast: Bool
	var settingVModel: SettingViewModel
	var colorScheme: ColorScheme
	let content: () -> Content

	var body: some View {
		HStack(alignment: .top, spacing: AppConstants.Spacing.small) {   // 🔥 smaller spacing

			// MARK: - Timeline Column (Compact)
			VStack(alignment: .center, spacing: 5) {
				DefaultTextView(
					title: timeText(from: activity.startTime),
					color: resolvedColor(for: activity.colorHex))
				.frame(maxWidth: .infinity, alignment: .leading)
				VStack(spacing: 0) {
					ZStack {
						Circle()
							.strokeBorder(resolvedColor(for: activity.colorHex), lineWidth: 3)
							.frame(width: 20, height: 20)

						Circle()
							.fill(resolvedColor(for: activity.colorHex).opacity(0.15))
							.frame(width: 12, height: 12)
					}

					if !isLast {
						Rectangle()
							.fill(resolvedColor(for: activity.colorHex))
							.frame(width: 3)
							.frame(maxHeight: .infinity)
					}
				}

			}
			.frame(width: 55) // 👈 Reduced from 80 → 55
			.fixedSize(horizontal: true, vertical: false)

			// MARK: - Activity Content
			content()
				.frame(maxWidth: .infinity, alignment: .leading)
		}
	}

	// If startTime is Date
	private func timeText(from date: Date) -> String {
		let f = DateFormatter()
		f.timeStyle = .short
		return f.string(from: date)
	}
}

// MARK: - Preview

#Preview {
    
    // Sample preview data
    let dummyActivities: [ActivityTaskModel] = []
    let dummyColorScheme = ColorScheme.light
    let settingsVM = SettingViewModel()
    // Create a mock in-memory model container
    let container = try! ModelContainer(
        for: ActivityTaskModel.self, EasyStride.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    DisplayBothRepeatAndReminderActivityView(
        settingVModel: settingsVM,
        colorScheme: dummyColorScheme,
        activities: dummyActivities,
        modelContext: container.mainContext,
        historyVModel:  HistoryViewModel(settingViewModel: SettingViewModel()),
        mainVModel: MainViewModel(),
        dragOffset: .constant(.zero),
        sidePosition: .constant(0)
    )
    .environment(SettingViewModel())
}

