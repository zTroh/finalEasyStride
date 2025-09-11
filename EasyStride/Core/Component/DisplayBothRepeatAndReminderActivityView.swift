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
                    ForEach(filterOutCompleted) { activity in
                        DisplayTodayActivityCellView(
                            activity: activity,
                            activities: activities,
                            currentDay: currentDay,
                            opacity: shouldUseDarkBackground,
                            enableVibration: settingVModel.inAppHaptics,
                            weekStart: settingVModel.weekStart,
                            modelContext: modelContext,
                            activityStrikethrough: settingVModel.activityStrikethrough,
                            mainVModel: mainVModel,
                            dragOffset: $dragOffset,
                            sidePosition: $sidePosition
                        )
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

    /// Determines whether the background is dark based on user settings and system color scheme.
    private var shouldUseDarkBackground: Bool {
        if settingVModel.selectedBackgroundColor == .system {
            return colorScheme == .dark
        } else {
            return settingVModel.backgroundColor() == .dark
        }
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

