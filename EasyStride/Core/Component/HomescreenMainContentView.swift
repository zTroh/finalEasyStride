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
    // MARK: - Query
    // SwiftData query to fetch current day's activities including spontaneous ones.
    @Query(filter: ActivityTaskModel.allCurrentActivityiesWithSpontaneous())
    private var activities: [ActivityTaskModel]
    
    // MARK: - Bindings
    @Bindable var mainVModel: MainViewModel
    @Bindable var settingVModel: SettingViewModel
    @Bindable var historyVModel: HistoryViewModel
    @Binding var animationStates: [(scale: CGFloat, offset: CGFloat, visible: Bool)]
    @Binding var dragOffset: CGSize
    @Binding var sidePosition: CGFloat
    @Binding  var showTaskViewSheet: Bool
    
    
    // MARK: - State
    var colorScheme: ColorScheme
    var modelContext: ModelContext
    @State private var playConfitte: LottiePlaybackMode = .paused
    @State private var alert: AppAlert?
    @Namespace private var namespace
    // MARK: - Activity Status Utilities
    
    /// Checks if there are any activities scheduled for today.
    /// - Returns: true if there are activities in the activities array; otherwise, false.
    var isCurrrentActivitySizeZero: Bool { !activities.isEmpty }
    /// Filters and returns only the non-recurring (non-regular) activities for today.
    /// - Use this to separate one-time or spontaneous tasks from routines.
    /// - Returns: An array of ActivityTaskModel where regular is false.
    var currentActiveActivities: [ActivityTaskModel] { activities.filter { !$0.regular } }
    
    var isAllActivitiesComplated: Bool {
        settingVModel.removeComplatedActivities && activities.allSatisfy { $0.isCompleteString == true } && !activities.isEmpty
    }
    // MARK: - Body
    var body: some View {
        ZStack()  {
            
            
            // Show both routines + reminders if screen is not offset
            if sidePosition  == 0 && isCurrrentActivitySizeZero {
                DisplayBothRepeatAndReminderActivityView(settingVModel: settingVModel, colorScheme: colorScheme, activities: activities,currentDay: mainVModel.dayStatus, modelContext: modelContext, historyVModel: historyVModel, mainVModel: mainVModel, dragOffset:$dragOffset, sidePosition: $sidePosition)
                
            }
            
            if let dayStatus = mainVModel.dayStatus, let status = dayStatus.status, (
                sidePosition != 0 || isAllActivitiesComplated) {
                // Show AnswerStatus icon if user already selected status
                AnswerStatus(
                    image: mainVModel.convert(dayStatus: status),
                    color: settingVModel.returnStatusColor(dayStatus: status),
                    isCurrrentActivitySizeZero: !activities.isEmpty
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
                            resetTasksToPending()
                            clearStatus()
                            resetAnimationStates()
                            attemptSaveContext(context: modelContext) { alert = $0 }
                        }
                    } label: {
                        Label("Change", systemImage: "pencil")
                    }
                }
            }
            
            CreateLottieView(playConfitte: $playConfitte)
            
        }
        .ignoresSafeArea()
        // END OF ZSTACK
        .overlay(alignment: .bottom, content: {
                if mainVModel.dayStatus == nil || mainVModel.dayStatus?.status == Status.none {
                    iconRowView
                        .padding(.bottom)
                }
        })
        .animation(.easeInOut, value: mainVModel.dayStatus)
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
        ZStack {
            if #available(iOS 20.6, *) {
                GlassEffectContainer(
                    spacing: AppConstants.Spacing.small) {
                        HStack {
                            ForEach(0..<animationStates.count, id: \.self) { index in
                                let status: Status = index == 0 ? .checked : (index == 1 ? .xmark : .neutral)
                                Button {
                                    withAnimation {
                                        if settingVModel.inAppHaptics {
                                            triggerVibration(for: .impactOccurred)
                                        }
                                        updateOrCreateCurrentDay(status)
                                        if activities.isEmpty && status != .xmark || status == .checked {
                                            playConfitte = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))
                                        }
                                        updateTasks(with: status)
                                        attemptSaveContext(context: modelContext) { alert = $0 }
                                    }
                                    
                                    if status != .none {
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                            withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
                                                sidePosition = UIScreen.main.bounds.width
                                            }
                                        }
                                        
                                        if !settingVModel.removeComplatedActivities {
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
                                                    withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
                                                        sidePosition = 0
                                                        dragOffset = .zero
                                                    }
                                                }
                                        }
                                    }
                                    
 

                                } label: {
                                    ScalableImageView(
                                        imageName: mainVModel.convert(dayStatus: status),
                                        baseSize: UIDevice.current.userInterfaceIdiom == .phone ? 50 : 60,
                                        sizeMultiplier: 1.5,
                                        maxSize: UIDevice.current.userInterfaceIdiom == .phone ? 60 : 70
                                    )
                                    .foregroundStyle(settingVModel.returnStatusColor(dayStatus: status))
                                    .padding(AppConstants.Spacing.small)
                                    .glassEffect()
                                    .glassEffectUnion(id: "1", namespace: namespace)
                                }
                            }
                        } // END OG HSTACK
                        .padding(.horizontal)
                        .onAppear { startAnimationSequence() }
                    }
            } else {
                HStack {
                    ForEach(0..<animationStates.count, id: \.self) { index in
                        imageView(for: index)
                        if index < animationStates.count - 1 { Spacer() }
                    }
                } // END OG HSTACK
                .padding(.horizontal)
                .onAppear { startAnimationSequence() }
            }
        }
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
                        updateOrCreateCurrentDay(status)
                        if activities.isEmpty && status != .xmark || status == .checked {
                            playConfitte = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))
                        }
                        updateTasks(with: status)
                        attemptSaveContext(context: modelContext) { alert = $0 }
                    }
                    if status != .none {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
                                sidePosition = UIScreen.main.bounds.width
                            }
                        }
                        
                        if !settingVModel.removeComplatedActivities {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
                                    withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
                                        sidePosition = 0
                                        dragOffset = .zero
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
        } // END OF GRUOP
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
    /// Updates or creates EasyStride with a given status.
    private func updateOrCreateCurrentDay(_ status: Status) {
        guard let _ = mainVModel.dayStatus else {
            createNewCurrentDay(activities: activities, modelContext: modelContext, status: status) { newEasyDay in
                mainVModel.dayStatus = newEasyDay
            }
            return
        }
        mainVModel.dayStatus?.status = status
        mainVModel.dayStatus?.stateString = status.rawValue
    }
    /// Updates all spontaneous activities to the selected status.
    private func updateTasks(with status: Status) {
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
                default:
                    break
            }
        }
    }
    
    /// Resets spontaneous activities to pending.
    private func resetTasksToPending() {
        currentActiveActivities.forEach {
            $0.isComplete = .pending
            $0.complationTime = nil
            $0.isCompleteString = false
        }
    }
    /// Sets current day's status to `.none`.
    private func clearStatus() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            mainVModel.dayStatus?.status = Status.none
            mainVModel.dayStatus?.stateString = Status.none.rawValue
        }
    }
    //
    //    /// Resets all animation icons to hidden state.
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
        .modifier(GlassEffectIfAvailableModifier(color: Color.clear))
    }
}

#Preview {
    // Create a mock in-memory model container
    let container = try! ModelContainer(
        for: ActivityTaskModel.self, EasyStride.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    
    // Create mock view models
    let settingVM = SettingViewModel()
    let mainVM = MainViewModel()
    let historyVM = HistoryViewModel()
    
    
    // Manually inject sample data if needed
    // let mockActivity = ActivityTaskModel(...) // Optional for preview realism
    // container.mainContext.insert(mockActivity)
    
    HomescreenMainContentView(
        mainVModel: mainVM,
        settingVModel: settingVM,
        historyVModel: historyVM,
 animationStates: .constant([
            (scale: 0.5, offset: -200, visible: false),
            (scale: 0.5, offset: -200, visible: false),
            (scale: 0.5, offset: -200, visible: false)
        ]),
        dragOffset: .constant(.zero),
        sidePosition: .constant(0),
        showTaskViewSheet:
                .constant(
                    true
                ),
        colorScheme: .light,
        // 👈 Specify .light or .dark
        modelContext: container.mainContext // 👈 Pass the context from the container
    )
    .environment(settingVM)
    .environment(mainVM)
    .modelContainer(container)
}
