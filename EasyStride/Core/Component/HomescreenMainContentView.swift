//
//  HomescreenMainContentView.swift
//  EasyStride
//
//  Created by Zlanny on 12/25/24.
//

import SwiftUI
import SwiftData
import UIKit


/// Main content view for the Home screen.
/// Displays daily reminders, repeated routines, and status icons with animations.
struct HomescreenMainContentView: View {
    // MARK: - Query

    // MARK: - Bindings
    @Bindable var mainVModel: MainViewModel
    @Bindable var settingVModel: SettingViewModel
    @Bindable var historyVModel: HistoryViewModel
    @Binding var animationStates: [(scale: CGFloat, offset: CGFloat, visible: Bool)]
    @Binding var dragOffset: CGSize
    @Binding var sidePosition: CGFloat
    @Binding var showTaskViewSheet: Bool
    
    // MARK: - State
    var easyDay: EasyStride?
    var activities: [ActivityTaskModel]
    var colorScheme: ColorScheme
    var modelContext: ModelContext
    @Namespace private var namespace
    
    // MARK: - Activity Status Utilities
    
    /// Filters and returns only the non-recurring (non-regular) activities for today.
    /// - Use this to separate one-time or spontaneous tasks from routines.
    var currentActiveActivities: [ActivityTaskModel] { activities.filter { !$0.regular } }
    
    var isAllActivitiesCompleted: Bool {
        settingVModel.removeComplatedActivities && activities.allSatisfy { $0.isCompleteString == true } && !activities.isEmpty
    }
    
    // MARK: - Body
    var body: some View {
        let hasActivities = !activities.isEmpty
        let allCompleted = isAllActivitiesCompleted
        let currentDayStatus = mainVModel.dayStatus
        let sidePos = sidePosition
        
        ZStack {
            // Show both routines + reminders if screen is not offset
            if sidePos == 0 && hasActivities {
               
                    DisplayBothRepeatAndReminderActivityView(
                        settingVModel: settingVModel,
                        colorScheme: colorScheme,
                        activities: activities,
                        currentDay: currentDayStatus,
                        modelContext: modelContext,
                        historyVModel: historyVModel,
                        mainVModel: mainVModel,
                        dragOffset: $dragOffset,
                        sidePosition: $sidePosition
                    )
                    .animation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2), value: sidePos)
                
               
            }
            
            if let dayStatus = easyDay, let status = dayStatus.status, status != .none, mainVModel.dayStatus != .none {
                let shouldShow = activities.isEmpty || allCompleted || sidePos != 0
                if shouldShow {
                    AnswerStatus(
                        image: mainVModel.convert(dayStatus: status),
                        color: settingVModel.returnStatusColor(dayStatus: status),
                        isCurrrentActivitySizeZero: hasActivities
                    )
                    .onTapGesture {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
                            sidePosition = 0
                            dragOffset = .zero
                        }
                    }
                }
            }
            CreateLottieView(playConfitte: Binding(
                get: { mainVModel.playConfitte },
                set: { mainVModel.playConfitte = $0 }
            ))
        }
        .ignoresSafeArea(edges: .bottom)
        // END OF ZSTACK
        .overlay(alignment: .bottom) {
            if currentDayStatus == nil || currentDayStatus?.status == Status.none {
                iconRowView
                    .padding(.bottom)
            }
        }
        .animation(.easeInOut, value: currentDayStatus)
        
        .onAppear {
    
            if let easyDay, let status = easyDay.status, status != .none {
                sidePosition = UIScreen.main.bounds.width
                guard status != .checked && status != .xmark else { return }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
                            sidePosition = 0
                            dragOffset = .zero
                        }
                    }
                
            }
        }
    }
    
    // MARK: - Subviews
    
    /// Animated icon row (appears when no status is selected)
    private var iconRowView: some View {
        ZStack {
            if #available(iOS 20.6, *) {
                GlassEffectContainer(spacing: AppConstants.Spacing.small) {
                    HStack {
                        ForEach(0..<3, id: \.self) { index in
                            let status: Status = index == 0 ? .checked : (index == 1 ? .xmark : .neutral)
                            Button {
                                

















                                withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
                                    if settingVModel.inAppHaptics {
                                        triggerVibration(for: .impactOccurred)
                                    }
                                    updateOrCreateCurrentDay(status)
                                    if activities.isEmpty && status != .xmark || status == .checked {
                                        mainVModel.playConfitte = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))
                                    }
                                    updateTasks(with: status)
                                    attemptSaveContext(context: modelContext) { _ in }
                                }
                                
                                guard status != .none else { return }
                                
                                let delay: Double = (status == .neutral) ? 0.1 : 1.5
                                DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(Int(delay * 1000))) {
                                    withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
                                        sidePosition = UIScreen.main.bounds.width
                                    }
                                }
                                
                                guard status != .checked && status != .xmark else { return }
                                
                                if !settingVModel.removeComplatedActivities, !activities.isEmpty {
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                        withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
                                            sidePosition = 0
                                            dragOffset = .zero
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
                                .glassEffect(.regular.interactive())
                                .glassEffectUnion(id: "1", namespace: namespace)
                            }
                        }
                    } // END OG HSTACK
                    .padding(.horizontal)
                }
            } else {
                HStack {
                    ForEach(0..<animationStates.count, id: \.self) { index in
                        imageView(for: index)
                        if index < animationStates.count - 1 { Spacer() }
                    }
                } // END OG HSTACK
                .padding(.horizontal)
                .onAppear {
                    let delays: [Double] = [0.1, 0.2, 0.3]
                    for (index, delay) in delays.enumerated() {
                        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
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
                            mainVModel.playConfitte = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))
                        }
                        updateTasks(with: status)
                        attemptSaveContext(context: modelContext) { _ in }
                    }
                    
                    guard status != .none else { return }
                    
                    let delay: Double = (status == .neutral) ? 0.1 : 1.5
                    DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(Int(delay * 1000))) {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
                            sidePosition = UIScreen.main.bounds.width
                        }
                    }
                    
                    guard status != .checked && status != .xmark else { return }
                    
                    if !settingVModel.removeComplatedActivities, !activities.isEmpty {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.55, blendDuration: 0.2)) {
                                sidePosition = 0
                                dragOffset = .zero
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
                        settingVModel.returnStatusColor(dayStatus: status)
                            .shadow(.inner(color: .white.opacity(0.3), radius: 3, x: 1, y: 1))
                            .shadow(.drop(radius: 5, x: 5, y: 5))
                    )
                }
            }
        }
    }
    
    // MARK: - Animation Helpers

    // MARK: - Logic
    private func changeDayStatus() {
        let userDefaults = UserDefaults.standard
        let currentDate = Date()
        let calendar = Calendar.current

        // ✅ Skip message regeneration if already done today
        if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
           calendar.isDate(lastSavedDate, inSameDayAs: currentDate) {


            return
        }
        Task(priority: .background) {
            let bgManager = BackgroundManger(modelContainer: modelContext.container)
            await bgManager
                .synchronizeActivityTasks(
                    weekStart: settingVModel.weekStart
                )
            let now = Date()

            let _ = EasyStride(
                date: now,
                dayOfMonth: Calendar.current.component(.day, from: now),
                status: Status.none,
                dateMarked: now
            )
            await MainActor.run {
                attemptSaveContext(
                    context: modelContext
                )
            }
        }
    }
    /// Updates or creates EasyStride with a given status.
    private func updateOrCreateCurrentDay(_ status: Status) {
        if mainVModel.dayStatus == nil {
            createNewCurrentDay(activities: activities, modelContext: modelContext, status: status) { newEasyDay in
                mainVModel.dayStatus = newEasyDay
            }
        } else {
            mainVModel.dayStatus?.status = status
            mainVModel.dayStatus?.stateString = status.rawValue
        }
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
}

// MARK: - AnswerStatus View (large icon that appears after selection)

/// A large status icon (for checked, neutral, or xmark days)
fileprivate struct AnswerStatus: View {
    let image: String
    let color: Color
    let isCurrrentActivitySizeZero: Bool
    
    private static let baseSizePhone: CGFloat = 90
    private static let baseSizePad: CGFloat = 250
    private static let maxSizePhone: CGFloat = 140
    private static let maxSizePad: CGFloat = 300
    
    var body: some View {
        let baseSize: CGFloat = UIDevice.current.userInterfaceIdiom == .phone ? Self.baseSizePhone : Self.baseSizePad
        let maxSize: CGFloat = UIDevice.current.userInterfaceIdiom == .phone ? Self.maxSizePhone : Self.maxSizePad
        
        ScalableImageView(
            imageName: image,
            baseSize: baseSize + 50,
            sizeMultiplier: 2.0,
            maxSize: maxSize + 50
        )
        .foregroundStyle(
            color
                .shadow(.inner(color: .black.opacity(0.3), radius: 3, x: 1, y: 1))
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
    let historyVM = HistoryViewModel(settingViewModel: SettingViewModel())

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
        showTaskViewSheet: .constant(true),
        activities: [],
        colorScheme: .light,
        // 👈 Specify .light or .dark
        modelContext: container.mainContext // 👈 Pass the context from the container
    )
    .environment(settingVM)
    .environment(mainVM)
    .modelContainer(container)
}

