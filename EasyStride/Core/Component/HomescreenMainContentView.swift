//
//  HomescreenMainContentView.swift
//  EasyStride
//
//  Created by Zlanny on 12/25/24.
//

import SwiftUI
import SwiftData
import UIKit
import Lottie

/// Main content view for the Home screen.
/// Displays daily reminders, repeated routines, and status icons with animations.
struct HomescreenMainContentView: View {
    // MARK: - Environment + State
    @Environment(SettingViewModel.self) private var settingVModel
    @Environment(MainViewModel.self) private var mainVModel
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    // Fetch today's activities from SwiftData
    @Query(filter: ActivityTaskModel.allCurrentActivityiesWithSpontaneous()) private var activities: [ActivityTaskModel]
    
    @Binding var animationStates: [(scale: CGFloat, offset: CGFloat, visible: Bool)]
    @State private var playConfitte: LottiePlaybackMode = .paused
    @State private var alert: AppAlert?
    /// Offset for drag gestures.
    @Binding var dragOffset: CGSize
    /// Position of the content area when dragged.
    @Binding var sidePosition: CGFloat
    // Check if there are activities today
    var isCurrrentActivitySizeZero: Bool {
        !activities.isEmpty
    }
    var currentActiveActivities: [ActivityTaskModel] {
        activities.filter { !$0.regular }
    }
    // MARK: - Body
    var body: some View {
        ZStack {
            VStack(spacing: AppConstants.Spacing.small) {
                if sidePosition  == 0 && isCurrrentActivitySizeZero {
                    DisplayBothRepeatAndReminderActivityView(colorScheme: colorScheme, activities: activities, currentDay: mainVModel.dayStatus, settingVModel: settingVModel,dragOffset: $dragOffset, sidePosition: $sidePosition)
                } else {
                    Spacer()
                }
                
                if let firstDay = mainVModel.dayStatus,
                   let status = firstDay.status,
                   status != .none {
                    AnswerStatus(
                        image: mainVModel.convert(dayStatus: status),
                        color: settingVModel.returnStatusColor(dayStatus: status),
                        isCurrrentActivitySizeZero: isCurrrentActivitySizeZero
                    )
                    .onTapGesture {
                        withAnimation {
                            sidePosition = 0
                            dragOffset = .zero
                        }
                    }
                    .contextMenu {
                        Button {
                            withAnimation {
                                if settingVModel.inAppHaptics {
                                    triggerVibration(for: .impactOccurred)
                                }
                                maekAllTodayTasksAsPending()
                                changeStatus()
                                resetAnimationStates()
                                attemptSaveContext(context: modelContext) {  generatedAlert in
                                    alert = generatedAlert
                                }
                            }
                        } label: {
                            Label("Change", systemImage: "pencil")
                        }
                    }
                    Spacer()
                } else {
                    iconRowView
                }
            }
            .animation(.easeInOut, value: mainVModel.dayStatus)
            // 🎉 Lottie confetti animation
            CreateLottieView(playConfitte: $playConfitte)
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            playConfettiIfNeeded()
        }
        .onAppear {
            playConfettiIfNeeded()
            
        }
        .onDisappear {
            playConfitte = .playing(.fromProgress(0, toProgress: 0, loopMode: .autoReverse))
        }
    }
    
    // MARK: - Subviews
    
    /// Animated icon row (appears when no status is selected)
    private var iconRowView: some View {
        HStack {
            ForEach(0..<animationStates.count, id: \.self) { index in
                imageView(for: index)
                if index < animationStates.count - 1 { Spacer() }
            }
        }
        .padding(.horizontal)
        .onAppear { startAnimationSequence() }
    }
    
    /// Status icon (animated scale/offset)
    private func imageView(for index: Int) -> some View {
        let status: Status = index == 0 ? .checked : (index == 1 ? .xmark : .neutral)
        let (scale, offset, isVisible) = animationStates[index]
        
        return Group {
            if isVisible {
                Button {
                    withAnimation {
                        if settingVModel.inAppHaptics {
                            triggerVibration(for: .impactOccurred)
                        }
                        saveEasyStride(dayStatus: status)
                        
                        if (activities.isEmpty && status != .xmark) || (status == .checked) {
                            playConfitte = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))
                        }
                        maekAllTodayTasks(with: status)
                        attemptSaveContext(context: modelContext) {  generatedAlert in
                            alert = generatedAlert
                        }
                    }
                } label: {
                    ScalableImageView(
                        imageName: mainVModel.convert(dayStatus: status),
                        baseSize: UIDevice.current.userInterfaceIdiom == .phone ? 80 : 120,
                        sizeMultiplier: 1.5,
                        maxSize: UIDevice.current.userInterfaceIdiom == .phone ? 100 : 200
                    )
                    .scaleEffect(scale)
                    .offset(y: offset)
                    .transition(.scale)
                    .foregroundStyle(
                        settingVModel.returnStatusColor(dayStatus: status)
                            .shadow(.inner(color: .white.opacity(0.3), radius: 3, x: 1, y: 1))
                            .shadow(.drop(radius: 5, x: 5, y: 5))
                    )
                }
            }
        }
    }
    
    // MARK: - Animation Helpers
    
    /// Begins the icon row's scale/slide animation with delays
    private func startAnimationSequence() {
        let delays: [Double] = [0.1, 0.2, 0.3]
        
        for index in delays.indices {
            DispatchQueue.main.asyncAfter(deadline: .now() + delays[index]) {
                withAnimation {
                    animationStates[index].visible = true
                }
                withAnimation(.easeIn(duration: 0.3)) {
                    animationStates[index].scale = 1.0
                    animationStates[index].offset = 0
                }
            }
        }
    }
    
    /// Triggers the confetti animation based on status
    private func playConfettiIfNeeded() {
        guard let status = mainVModel.dayStatus?.status else { return }
        if (status == .checked || status == .neutral) && activities.isEmpty {
            triggerVibration(for: .success)
            playConfitte = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))
        }
    }
    
    // MARK: - Logic
    
    /// Saves or updates the `EasyStride` with a given status.
    private func saveEasyStride(dayStatus: Status) {
        if mainVModel.dayStatus == nil {
            createNewEasyStride(with: dayStatus)
        } else {
            updateExistingEasyStride(with: dayStatus)
        }
    }
    
    /// Creates a new `EasyStride` entry.
    private func createNewEasyStride(with dayStatus: Status) {
        let currentDate = Date()
        let newItem = EasyStride(
            date: currentDate,
            dayOfMonth: Calendar.current.component(.day, from: currentDate),
            status: dayStatus,
            dateMarked: currentDate,
            stateString: dayStatus.rawValue
        )
        mainVModel.dayStatus = newItem
        modelContext.insert(newItem)
    }
    
    /// Updates the current day’s status.
    private func updateExistingEasyStride(with dayStatus: Status) {
        mainVModel.dayStatus?.status = dayStatus
        mainVModel.dayStatus?.stateString = dayStatus.rawValue
        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }
    /// Resets activities to pending.
    private func maekAllTodayTasks( with status: Status) {

        currentActiveActivities.forEach {
            switch status {
            case .checked:
                $0.isComplete = .complete
                $0.complationTime = Date()
                $0.isCompleteString = true
            case .xmark:
                $0.isComplete = .xmardown
                $0.complationTime = nil
                $0.isCompleteString = false
            case .neutral: break
                
            default:
                return
            }
           
        }
    }
    /// Resets activities to pending.
    private func maekAllTodayTasksAsPending() {

        currentActiveActivities.forEach {
            $0.isComplete = .pending
            $0.complationTime = nil
            $0.isCompleteString = false
        }
    }
    
    /// Updates current day status to `.none`.
    private func changeStatus() {
        // ⚠️ Delay the update slightly to give time for the context menu to dismiss
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            mainVModel.dayStatus?.status = Status.none
            mainVModel.dayStatus?.stateString = Status.none.rawValue
        }
    }
    
    
    /// Resets all animation icons to hidden state.
    private func resetAnimationStates() {
        animationStates = Array(repeating: (3.0, -300, false), count: 3)
    }
    
    /// Resets the side position to zero, returning the content to its default location.
    private func resetSidePosition() {
        withAnimation(.spring()) {
            sidePosition = 0
            dragOffset = .zero
        }
    }
    
}

// MARK: - AnswerStatus View (large icon that appears after selection)

/// A large status icon (for checked, neutral, or xmark days)
fileprivate struct AnswerStatus: View {
    let image: String
    let color: Color
    let isCurrrentActivitySizeZero: Bool
    
    var body: some View {
        let baseSize: CGFloat = UIDevice.current.userInterfaceIdiom == .phone ? 90 : 250
        let maxSize: CGFloat = UIDevice.current.userInterfaceIdiom == .phone ? 140 : 300
        
        ScalableImageView(
            imageName: image,
            baseSize: isCurrrentActivitySizeZero ? baseSize : baseSize + 50,
            sizeMultiplier: 2.0,
            maxSize: isCurrrentActivitySizeZero ? maxSize : maxSize + 50
        )
        .foregroundStyle(
            color.shadow(.inner(color: .black.opacity(0.3), radius: 3, x: 1, y: 1))
                .shadow(.drop(radius: 5, x: 5, y: 5))
        )
    }
}

#Preview {
    HomescreenMainContentView(
        animationStates: .constant([
            (scale: 0.5, offset: -200, visible: false),
            (scale: 0.5, offset: -200, visible: false),
            (scale: 0.5, offset: -200, visible: false)
        ]), dragOffset: .constant(.zero), sidePosition: .constant(0)
    )
}
