
import SwiftUI
import SwiftData
import Lottie
import UIKit

// MARK: - DisplayBothRepeatAndReminderActivityView
/// A view to display repeated and reminder activities in a scrollable, draggable interface.
struct DisplayBothRepeatAndReminderActivityView: View {
    // MARK: - Properties
    let colorScheme: ColorScheme
    var activities: [ActivityTaskModel]
    let currentDay: EasyStride?
    
//    var mainVModel: MainViewModel
    @State var settingVModel: SettingViewModel
    @Binding var dragOffset: CGSize
    @Binding var sidePosition: CGFloat
    @State private var isDragging = false
    @State private var isOffScreen: Bool = true // Determines if the view starts off-screen.

//    var currentActiveActivities: [ActivityTaskModel] {
//        activities.filter { !$0.regular }
//    }
    // MARK: - Body
    var body: some View {
        ZStack {
            ScrollView(showsIndicators: false) {
                LazyVStack {
                    ForEach(activities) { activity in
                        DisplayTodayActivityCellView(activity: activity, activities: activities, currentDay: currentDay, opacity: settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? true : false : settingVModel.backgroundColor() == .dark ? true : false, enableVibration: settingVModel.inAppHaptics)
                    }
                }
                .padding()
            }
        }
        .offset(x: isOffScreen ? UIScreen.main.bounds.width : dragOffset.width + sidePosition)
        .gesture(dragGesture)
        .shadow(radius: isDragging ? 10 : 5)
        .onAppear(perform: evaluateOffScreenState)
        .onChange(of: activities.isEmpty) {
            withAnimation {
                isOffScreen = activities.isEmpty
            }
        }
    }
    // MARK: - Gesture
    /// Handles drag gestures to update position.
    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { gesture in
                if currentDay?.status != Status.none {
                    dragOffset = gesture.translation
                    isDragging = true
                }
            }
            .onEnded { _ in
                withAnimation(.spring()) {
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
    /// Evaluates if the view should start off-screen.
    private func evaluateOffScreenState() {
        isOffScreen = activities.isEmpty
    }
    
}


#Preview {
    
}
