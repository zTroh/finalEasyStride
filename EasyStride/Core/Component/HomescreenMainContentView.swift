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


/// A View representing the main content area of the `HomeView`.
/// It manages the display of reminders and repeated tasks, along with animations and gestures.
struct HomescreenMainContentView: View {
    // MARK: - Properties
    @Environment(SettingViewModel.self) private var settingVModel
    @Environment(MainViewModel.self)  private var mainVModel: MainViewModel
    @Environment(\.modelContext) private var modelContext
    /// Array to track animation states for scaling, offsetting, and visibility.
    @Binding var animationStates: [(scale: CGFloat, offset: CGFloat, visible: Bool)]
    @State private var playConfitte:LottiePlaybackMode = .paused
    @Query(filter: ActivityTaskModel.currentPredicate()) private var activities: [ActivityTaskModel]
    
    
    var isCurrrentActivitySizeZeo: Bool {
        return activities.count > 0 ? true : false
    }
    // MARK: - Body
    var body: some View {
        ZStack {
            VStack(spacing: AppConstants.Spacing.small) {
                if activities.count > 0 {
                    // Display reminders and repeated tasks.
                    DisplayBothRepeatAndReminderActivityView(
                        activity: activities, currentDay: mainVModel.dayStatus)
                } else {
                    Spacer()
                }
                // Show the answer status or icon row.
                if let firstDay = mainVModel.dayStatus, let status = firstDay.status, status != .none {
                    AnswerStatus(
                        image: mainVModel.convert(dayStatus: status),
                        color: settingVModel.returnStatusColor(dayStatus: status), isCurrrentActivitySizeZeo: activities.count > 0 ? true : false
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
            CreateLottieView(playConfitte: $playConfitte)
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            // Safely unwrap the current day's status
            guard let status = mainVModel.dayStatus?.status else { return }
            DispatchQueue.main.async {
                // Play confetti animation for specific statuses
                if (status == .checked || status == .neutral) && (activities.isEmpty){
                    triggerVibration(for: .success)
                    playConfitte = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))
                }
            }
        }
        .onAppear {
            guard let status = mainVModel.dayStatus?.status else { return }
            DispatchQueue.main.async {
                // Check if the side position needs adjustment
                if (status == .checked || status == .neutral) && (activities.isEmpty){
                    triggerVibration(for: .success)
                    playConfitte = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))
                }
            }
        }
        .onDisappear{
            DispatchQueue.main.async {
                playConfitte = .playing(.fromProgress(0, toProgress: 0, loopMode: .autoReverse))
            }
        }
        
    }
    /// Changes the status of the current day to `.none`.
    private func changeStatus() {
        withAnimation {
            mainVModel.dayStatus?.status = Status.none
        }
        saveContext(modelContext: modelContext)
    }
    /// Resets the animation states for the icon row view.
    private func resetAnimationStates() {
        animationStates = Array(repeating: (3.0, -300, false), count: 3)
    }
    
    
    // MARK: - Subviews
    /// A row of icons with animated appearance.
    private var iconRowView: some View {
        HStack {
            ForEach(0..<animationStates.count, id: \.self) { index in
                imageView(for: index)
                if index < animationStates.count - 1 {
                    Spacer()
                }
            }
        }
        .padding(.horizontal)
        .onAppear { startAnimationSequence() }
    }
    
    /// Generates an image view for the icon row based on animation states.
    private func imageView(for index: Int) -> some View {
        let status: Status = index == 0 ? .checked : (index == 1 ? .xmark : .neutral)
        let (scale, offset, isVisible) = animationStates[index]
        
        return Group {
            if isVisible {
                Button {
                    withAnimation {
                        // Trigger vibration feedback
                        triggerVibration(for: .impactOccurred)
                        
                        // Save the EasyStride with the current status
                        saveEasyStride(dayStatus: status)
                        
                        DispatchQueue.main.async {
                            // Determine behavior based on `sidePosition`, `status`, and activities
                            if (activities.isEmpty && status != .xmark) || (status == .checked) {
                                // Either no reminders/routines or checked/neutral status
                                if playConfitte != .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce)) {
                                    playConfitte = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))
                                }
                            }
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
                        settingVModel.returnStatusColor(dayStatus: status).shadow(.inner(color: .white.opacity(0.3), radius: 3, x: 1, y: 1))
                            .shadow(.drop(radius: 5, x: 5, y: 5))
                    )
                }
            }
        }
        .foregroundColor(.white)
    }
    
    /// Saves an `EasyStride` item with the given status.
    private func saveEasyStride(dayStatus: Status) {
        guard let _ = mainVModel.dayStatus else {
            createNewEasyStride(with: dayStatus)
            saveContext(modelContext: modelContext)
            return
        }
        autoComplateAllCurrentActivities(dayStatus: dayStatus)
        autoXmarkAllCurrentActivities(dayStatus: dayStatus)
        updateExistingEasyStride(with: dayStatus)
    }
    
    /// Creates a new `EasyStride` entry with the given status.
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
    
    /// Updates an existing `EasyStride` entry with the given status.
    private func updateExistingEasyStride(with dayStatus: Status) {
        mainVModel.dayStatus?.status = dayStatus
        saveContext(modelContext: modelContext)
    }
    /// Automatically completes all current activities for the given day status.
    private func autoComplateAllCurrentActivities(dayStatus: Status) {
        if dayStatus == .checked {
            activities.filter { $0.isComplete != .complete }.forEach { activity in
                activity.isComplete = .complete
                activity.isCompleteString = true
                activity.complationTime = Date()
            }
            // Save the updated context
            saveContext(modelContext: modelContext)
        }
    }
    
    /// Automatically Xmark all current activities for the given day status.
    private func autoXmarkAllCurrentActivities(dayStatus: Status) {
        if dayStatus == .xmark {
            activities.forEach { activity in
                activity.isComplete = .xmardown
                activity.isCompleteString = false
                activity.complationTime = nil
            }
            // Save the updated context
            saveContext(modelContext: modelContext)
        }
    }
    /// Automatically Xmark all current activities for the given day status.
    private func setStatusToDefault() {
        activities.forEach { activity in
            activity.isComplete = .pending
            activity.isCompleteString = false
            activity.complationTime = nil
        }
        // Save the updated context
        saveContext(modelContext: modelContext)
        
    }
    
    /// Starts the animation sequence for the icon row.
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
    
}

/// A scalable image view for displaying the current status.
///
/// This view adapts its size based on the screen type (iPhone or iPad) and the position
/// of the view. It also applies shadow effects for enhanced visual appeal.
fileprivate struct AnswerStatus: View {
    /// The name of the image to display.
    let image: String
    
    /// The color to apply to the image.
    let color: Color
    let isCurrrentActivitySizeZeo: Bool
    
    var body: some View {
        if UIDevice.current.userInterfaceIdiom == .phone {
            // iPhone layout: Smaller base and maximum sizes.
            ScalableImageView(
                imageName: image,
                baseSize: isCurrrentActivitySizeZeo ? 80 : 130,
                sizeMultiplier: 2.0,
                maxSize: isCurrrentActivitySizeZeo ? 130 : 250
            ).foregroundStyle(
                color.shadow(.inner(color: .white.opacity(0.3), radius: 3, x: 1, y: 1))
                    .shadow(.drop(radius: 5, x: 5, y: 5))
            )
        } else {
            // iPad layout: Larger base and maximum sizes.
            ScalableImageView(
                imageName: image,
                baseSize: isCurrrentActivitySizeZeo ? 250 : 200,
                sizeMultiplier: 2.0,
                maxSize: isCurrrentActivitySizeZeo ? 300 : 250
            ).foregroundStyle(
                color.shadow(.inner(color: .white.opacity(0.3), radius: 3, x: 1, y: 1))
                    .shadow(.drop(radius: 5, x: 5, y: 5))
            )
        }
    }
}


#Preview {
    HomescreenMainContentView(
        animationStates: .constant([(scale: 0, offset: 0, visible: true)])
    )
}
