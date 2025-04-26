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
    // Fetch today's activities from SwiftData
    @Query(filter: ActivityTaskModel.currentPredicate()) private var activities: [ActivityTaskModel]
    
    @Binding var animationStates: [(scale: CGFloat, offset: CGFloat, visible: Bool)]
    @State private var playConfitte: LottiePlaybackMode = .paused
    
    // Check if there are activities today
    var isCurrrentActivitySizeZero: Bool {
        !activities.isEmpty
    }
    
    // MARK: - Body
    var body: some View {
        ZStack {
            VStack(spacing: AppConstants.Spacing.small) {
                if isCurrrentActivitySizeZero {
                    DisplayBothRepeatAndReminderActivityView(activity: activities, currentDay: mainVModel.dayStatus, settingVModel: settingVModel)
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
                    .contextMenu {
                        Button {
                            withAnimation {
                                triggerVibration(for: .impactOccurred)
                                setStatusToDefault()
                                changeStatus()
                                resetAnimationStates()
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
                        triggerVibration(for: .impactOccurred)
                        saveEasyStride(dayStatus: status)
                        
                        if (activities.isEmpty && status != .xmark) || (status == .checked) {
                            playConfitte = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))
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
            autoComplateAllCurrentActivities(dayStatus: dayStatus)
            autoXmarkAllCurrentActivities(dayStatus: dayStatus)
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
            dateMarked: currentDate
        )
        mainVModel.dayStatus = newItem
        modelContext.insert(newItem)
    }
    
    /// Updates the current day’s status.
    private func updateExistingEasyStride(with dayStatus: Status) {
        mainVModel.dayStatus?.status = dayStatus
        saveContext(modelContext: modelContext)
    }
    
    /// Marks all current activities as completed (if checked).
    private func autoComplateAllCurrentActivities(dayStatus: Status) {
        if dayStatus == .checked {
            activities.filter { $0.isComplete != .complete }.forEach {
                $0.isComplete = .complete
                $0.isCompleteString = true
                $0.complationTime = Date()
            }
            saveContext(modelContext: modelContext)
        }
    }
    
    /// Marks all activities as "xmark" if that status is selected.
    private func autoXmarkAllCurrentActivities(dayStatus: Status) {
        if dayStatus == .xmark {
            activities.forEach {
                $0.isComplete = .xmardown
                $0.isCompleteString = false
                $0.complationTime = nil
            }
            saveContext(modelContext: modelContext)
        }
    }
    
    /// Resets activities to pending.
    private func setStatusToDefault() {
        activities.forEach {
            $0.isComplete = .pending
            $0.isCompleteString = false
            $0.complationTime = nil
        }
        saveContext(modelContext: modelContext)
    }
    
    /// Updates current day status to `.none`.
    private func changeStatus() {
        // ⚠️ Delay the update slightly to give time for the context menu to dismiss
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            mainVModel.dayStatus?.status = Status.none
            saveContext(modelContext: modelContext)
        }
    }
    
    
    /// Resets all animation icons to hidden state.
    private func resetAnimationStates() {
        animationStates = Array(repeating: (3.0, -300, false), count: 3)
    }
}

// MARK: - AnswerStatus View (large icon that appears after selection)

/// A large status icon (for checked, neutral, or xmark days)
fileprivate struct AnswerStatus: View {
    let image: String
    let color: Color
    let isCurrrentActivitySizeZero: Bool
    
    var body: some View {
        let baseSize: CGFloat = UIDevice.current.userInterfaceIdiom == .phone ? 80 : 250
        let maxSize: CGFloat = UIDevice.current.userInterfaceIdiom == .phone ? 130 : 300
        
        ScalableImageView(
            imageName: image,
            baseSize: isCurrrentActivitySizeZero ? baseSize : baseSize + 50,
            sizeMultiplier: 2.0,
            maxSize: isCurrrentActivitySizeZero ? maxSize : maxSize + 50
        )
        .foregroundStyle(
            color.shadow(.inner(color: .white.opacity(0.3), radius: 3, x: 1, y: 1))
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
        ])
    )
}
