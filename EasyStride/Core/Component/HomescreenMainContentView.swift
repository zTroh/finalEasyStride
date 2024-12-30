//
//  HomescreenMainContentView.swift
//  EasyStride
//
//  Created by Zlanny on 12/25/24.
//

import SwiftUI
import UIKit
import Lottie


/// A View representing the main content area of the `HomeView`.
/// It manages the display of reminders and repeated tasks, along with animations and gestures.
struct HomescreenMainContentView: View {
    // MARK: - Properties
    
    /// Query for fetching the current day's EasyStride data.
    let currentDay: [EasyStride]
    let reminders: [ReminderDataModel]
    let routines: [RoutineDataModel]
    /// Environment object for accessing application settings.
    @Environment(SettingViewModel.self) private var settingVModel
    @Environment(MainViewModel.self)  var mainVModel: MainViewModel
    /// Access to the SwiftData context.
    @Environment(\.modelContext) private var modelContext
    
    /// Home view model for managing application state.
    var homeVModel: HomeViewModel
    
    /// Binding to control the display of the inspector sheet.
    @Binding var showingInspector: Bool
    
    /// Array to track animation states for scaling, offsetting, and visibility.
    @State private var animationStates: [(scale: CGFloat, offset: CGFloat, visible: Bool)] = Array(repeating: (3.0, -300, false), count: 3)
    @State private var playConfitte:LottiePlaybackMode = .paused
    
    var isCurrrentActivitySizeZeo: Bool {
        return (reminders.count + routines.count) == 0 ? true : false
    }
    // MARK: - Body
    var body: some View {
        ZStack {
            VStack {
                if !isCurrrentActivitySizeZeo {
                    // Display reminders and repeated tasks.
                        let currentDay = currentDay.first
                        
                        DisplayBothRepeatAndReminderActivityView(
                            homeVModel: homeVModel,
                            riminders: reminders, routines: routines,
                            currentDay: currentDay, mainVModel: mainVModel,
                            showingInspector: $showingInspector
                        )
                } else {
                    Spacer()
                }
                
                // Show the answer status or icon row.
                if let firstDay = currentDay.first, let status = firstDay.status, status != .none {
//                    ZStack {
                        AnswerStatus(
                            image: homeVModel.convert(dayStatus: status),
                            color: settingVModel.returnStatusColor(dayStatus: status), isCurrrentActivitySizeZeo: isCurrrentActivitySizeZeo
                        )
                        .onTapGesture { handleStatusTap() }
                    Spacer()
                } else {
                    Spacer()
                    iconRowView
                }
            }
            .animation(.easeInOut, value: currentDay)
            LottieView(animation: .named("Confetti.json"))
                    .configure { lottieView in
                        lottieView.contentMode = .scaleAspectFill // Use a compatible content mode
                    }
                    .playbackMode(playConfitte)
                    .animationDidFinish { _ in
                        DispatchQueue.main.async {
                            playConfitte = .paused
                        }
                          }
                    .allowsHitTesting(false) // Prevents user interaction
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            // Safely unwrap the current day's status
            guard let status = currentDay.first?.status else { return }
            
           
            DispatchQueue.main.async {
                // Play confetti animation for specific statuses
                if (status == .checked || status == .neutral) && (routines.isEmpty && reminders.isEmpty){
                    triggerVibration(for: .success)
                    playConfitte = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))
                }
               }
        }
        .onAppear {
            guard let status = currentDay.first?.status else { return }
            DispatchQueue.main.async {
                // Check if the side position needs adjustment
                if (status == .checked || status == .neutral) && (routines.isEmpty && reminders.isEmpty){
                    playConfitte = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))
                }

                    animationStates = Array(repeating: (3.0, -300, false), count: 3)
//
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
                            if (reminders.isEmpty && routines.isEmpty && status != .xmark) || (status == .checked) {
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
                    .shadowModifier(radius: 3, xy: 3)
                    .offset(y: offset)
                    .transition(.scale)
                    .foregroundStyle(settingVModel.returnStatusColor(dayStatus: status))
                }
            }
        }
        .foregroundColor(.white)
    }
    
    // MARK: - Actions
    
    /// Handles tapping on the status view.
    private func handleStatusTap() {
        withAnimation {
            mainVModel.liveComplatedActivitySize = 0
            resetAnimationStates()
            changeStatus()
        }
    }
    
    /// Resets the animation states for the icon row view.
    private func resetAnimationStates() {
        animationStates = Array(repeating: (3.0, -300, false), count: 3)
    }
    
    /// Saves an `EasyStride` item with the given status.
    private func saveEasyStride(dayStatus: Status) {
        guard let currentDay = currentDay.first else {
            createNewEasyStride(with: dayStatus)
            saveContext()
            return
        }
        autoComplateAllCurrentActivities(dayStatus: dayStatus)
        autoXmarkAllCurrentActivities(dayStatus: dayStatus)
        updateExistingEasyStride(currentDay, with: dayStatus)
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
        
        switch dayStatus {
        case .checked:
            routines.filter { $0.status != .complete }.forEach { routine in
                routine.status = .complete
                print("Marking routine as complete: \(routine.title.name)")
                
                if !newItem.activities.contains(where: { $0.id == routine.id }) {
                    newItem.activities.append(ActivityEmoji(id: routine.id, name: routine.title.name))
                }
            }
            
            reminders.filter { $0.status != .complete }.forEach { reminder in
                reminder.status = .complete
                print("Marking reminder as complete: \(reminder.activities.name)")
            }
            mainVModel.incrementLiveComplatedActivitySize(by: routines.count + reminders.count)
            print("incrementLiveComplatedActivitySize(by: routines.count + reminders.count) \(mainVModel.liveComplatedActivitySize)")
            
        case .xmark:
            routines.forEach { routine in
                routine.status = .xmardown
                print("Marking routine as xmardown: \(routine.title.name)")
                newItem.activities.removeAll(where: { $0.id == routine.id })
            }
            
            reminders.filter { $0.status != .xmardown }.forEach { reminder in
                reminder.status = .xmardown
                print("Marking reminder as xmardown: \(reminder.activities.name)")
            }
            mainVModel.liveComplatedActivitySize = 0
        default:
            print("Unhandled status: \(dayStatus)")
        }
        
        modelContext.insert(newItem)
    }
    
    /// Updates an existing `EasyStride` entry with the given status.
    private func updateExistingEasyStride(_ existingDay: EasyStride, with dayStatus: Status) {
        existingDay.status = dayStatus
        saveContext()
    }
    
    /// Changes the status of the current day to `.none`.
    private func changeStatus() {
        withAnimation {
            guard let currentDay = currentDay.first else { return }
            autoDeselecteAllCurrentActivities()
            currentDay.status = Status.none
        }
        saveContext()
    }
    /// Automatically completes all current activities for the given day status.
    private func autoComplateAllCurrentActivities(dayStatus: Status) {
        guard let currentDay = currentDay.first, dayStatus == .checked else { return }
        print("Completing all current activities for dayStatus: \(dayStatus)")
        
        // Update routines
        routines.filter { $0.status != .complete }.forEach { routine in
            routine.status = .complete
            print("Marking routine as complete: \(routine.title.name)")
            
            // Add the routine activity to `currentDay.activities` if not already added
            if !currentDay.activities.contains(where: { $0.id == routine.id }) {
                currentDay.activities.append(ActivityEmoji(id: routine.id, name: routine.title.name))
            }
        }
        
        // Update reminders
        reminders.filter { $0.status != .complete }.forEach { reminder in
            reminder.status = .complete
            print("Marking reminder as complete: \(reminder.activities.name)")
        }
        mainVModel.incrementLiveComplatedActivitySize(by: routines.count + reminders.count)
        // Save the updated context
        saveContext()
    }
    
    /// Automatically Xmark all current activities for the given day status.
    private func autoXmarkAllCurrentActivities(dayStatus: Status) {
        guard let currentDay = currentDay.first, dayStatus == .xmark else { return }
        print("Deselecting all current activities for dayStatus: \(dayStatus)")
        
        // Update routines
        routines.forEach { routine in
            routine.status = .xmardown
            print("Marking routine as xmardown: \(routine.title.name)")
            currentDay.activities.removeAll(where: { $0.id == routine.id })
        }
        
        // Update reminders
        reminders.filter { $0.status != .xmardown }.forEach { reminder in
            reminder.status = .xmardown
            print("Marking reminder as xmardown: \(reminder.activities.name)")
        }
        mainVModel.liveComplatedActivitySize = 0
        // Save the updated context
        saveContext()
    }
    /// Automatically deselects all current activities for the given day status.
    private func autoDeselecteAllCurrentActivities() {
        guard let currentDay = currentDay.first else { return }
        
        // Update routines
        routines.forEach { routine in
            routine.status = .pending
            print("Marking routine as xmardown: \(routine.title.name)")
             currentDay.activities.removeAll(where: { $0.id == routine.id })
        }
        // Update reminders
        reminders.forEach { reminder in
            reminder.status = .pending
        }
        mainVModel.liveComplatedActivitySize = 0
        // Save the updated context
        saveContext()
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
    
    /// Saves changes to the SwiftData context.
    private func saveContext() {
        do {
            try modelContext.save()
            print("Context saved successfully!")
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
        }
    }
    
}

/// A draggable grabber view displayed at the edges of the screen.
///
/// This view displays a vertical stack of characters (e.g., "Tap") and is styled
/// with a translucent background. It's typically used for drag-and-drop interactions.
fileprivate struct GrabberView: View {
    /// The text displayed in the grabber view, shown vertically.
    let activityText = "Tap"
    
    var body: some View {
        VStack {
            // Display each character of `activityText` as a separate Text view.
            ForEach(Array(activityText), id: \.self) { text in
                Text(String(text))
            }
        }
        .frame(width: 35) // Fixed width for the grabber.
        .padding()
        .background(.ultraThinMaterial) // Use a translucent material for styling.
        .cornerRadius(10) // Rounded corners for aesthetics.
        .offset(y: -200) // Position adjustment for placement on the screen.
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
                baseSize: isCurrrentActivitySizeZeo ? 200 : 150,
                sizeMultiplier: 2.0,
                maxSize: isCurrrentActivitySizeZeo ? 250 : 200
            )
            .foregroundColor(color) // Apply the specified color.
            .shadowModifier(radius: 10, xy: 5) // Add a shadow for depth.
        } else {
            // iPad layout: Larger base and maximum sizes.
            ScalableImageView(
                imageName: image,
                baseSize: isCurrrentActivitySizeZeo ? 250 : 200,
                sizeMultiplier: 2.0,
                maxSize: isCurrrentActivitySizeZeo ? 300 : 250
            )
            .foregroundColor(color) // Apply the specified color.
            .shadowModifier(radius: 10, xy: 5) // Add a shadow for depth.
        }
    }
}
//#Preview {
//    HomescreenMainContentView(currentDay: [EasyStride], reminders: <#[ReminderDataModel]#>, routines: <#[RoutineDataModel]#>, homeVModel: <#HomeViewModel#>, showingInspector: <#Binding<Bool>#>, sidePosition: <#Binding<CGFloat>#>)
//}
