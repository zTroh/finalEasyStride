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
    var activities: [ActivityTaskModel]
    /// All curent day activities
    //    let currentActivities: [ActivityTaskModel]
    /// Environment object for accessing application settings.
    @Environment(SettingViewModel.self) private var settingVModel
    @Environment(MainViewModel.self)  private var mainVModel: MainViewModel
    /// Access to the SwiftData context.
    @Environment(\.modelContext) private var modelContext
    
    /// Home view model for managing application state.
    @Bindable var homeVModel: HomeViewModel
    
    /// Binding to control the display of the inspector sheet.
    @Binding var showingInspector: Bool
    
    /// Array to track animation states for scaling, offsetting, and visibility.
    @Binding var animationStates: [(scale: CGFloat, offset: CGFloat, visible: Bool)]
    @State private var playConfitte:LottiePlaybackMode = .paused
    
    var isCurrrentActivitySizeZeo: Bool {
        return activities.count > 0 ? true : false
    }
    // MARK: - Body
    var body: some View {
        ZStack {
            VStack(spacing: AppConstants.Spacing.small) {
                if isCurrrentActivitySizeZeo {
                    // Display reminders and repeated tasks.
                    DisplayBothRepeatAndReminderActivityView(
                        activity: activities, currentDay: mainVModel.dayStatus,selectedActivity: $homeVModel.selectedActivity,
                        showingInspector: $showingInspector
                    )
                } else {
                    Spacer()
                }
                // Show the answer status or icon row.
                if let firstDay = mainVModel.dayStatus, let status = firstDay.status, status != .none {
                    //                    ZStack {
                    AnswerStatus(
                        image: homeVModel.convert(dayStatus: status),
                        color: settingVModel.returnStatusColor(dayStatus: status), isCurrrentActivitySizeZeo: isCurrrentActivitySizeZeo
                    )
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
                animationStates = Array(repeating: (3.0, -300, false), count: 3)
            }
        }
        .onDisappear{
            DispatchQueue.main.async {
                playConfitte = .playing(.fromProgress(0, toProgress: 0, loopMode: .autoReverse))
            }
        }
        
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
                        imageName: homeVModel.convert(dayStatus: status),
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
        var count: Int = 0
        switch dayStatus {
        case .checked:
            activities.filter { $0.isComplete != .complete }.forEach { activity in
                activity.isComplete = .complete
                activity.isCompleteString = true
                count = count + 1
            }
            mainVModel.complatedActivity += count
        case .xmark:
            activities.forEach { activity in
                activity.isComplete = .xmardown
                activity.isCompleteString = false
                count = count + 1
            }
            mainVModel.complatedActivity -= count
        default:
            print("Unhandled status: \(dayStatus)")
        }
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
        var count: Int = 0
        if dayStatus == .checked {
            activities.filter { $0.isComplete != .complete }.forEach { activity in
                activity.isComplete = .complete
                activity.isCompleteString = true
                activity.complationTime = Date()
                count = count + 1
            }
            mainVModel.complatedActivity += count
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
            mainVModel.complatedActivity = 0
            // Save the updated context
            saveContext(modelContext: modelContext)
        }
    }
    
    /// Starts the animation sequence for the icon row.
    private func startAnimationSequence() {
        let delays: [Double] = [0.2, 0.4, 0.6]
        
        for index in delays.indices {
            DispatchQueue.main.asyncAfter(deadline: .now() + delays[index]) {
                withAnimation {
                    animationStates[index].visible = true
                }
                withAnimation(.easeIn(duration: 0.5)) {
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


//#Preview {
//    HomescreenMainContentView(currentDay: [EasyStride], reminders: <#[ReminderDataModel]#>, routines: <#[RoutineDataModel]#>, homeVModel: <#HomeViewModel#>, showingInspector: <#Binding<Bool>#>, sidePosition: <#Binding<CGFloat>#>)
//}
