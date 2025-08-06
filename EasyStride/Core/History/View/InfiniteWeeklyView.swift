//
//  InfiniteWeeklyView.swift
//  EasyStride
//
//  Created by Zlanny on 8/2/25.
//

import SwiftUI
import SwiftData
import CoreData

struct InfiniteWeeklyView: View {
    // MARK: - ViewModels
    @Bindable var settingVModel: SettingViewModel
    @Bindable var historyVModel: HistoryViewModel
    
    // MARK: - Bindings
    @Binding var selectedDay: EasyStride?
    
    // MARK: - External Dependencies
    var weekStart: WeekStart
    var modelContext: ModelContext
    var colorScheme: ColorScheme
    
    // MARK: - State
    @State private var days: [EasyStride] = []
    @State private var activities: [ActivityTaskModel] = []
    @State private var routines: [RoutineDataModel] = []
    @State private var showSheet: Bool = false
    @State private var currentDaySetIndex: Int = 0
    @State private var autoScrollManager = AutoScrollManager()
    @State private var cachedDaySets: [[EasyStride]] = []
    @State private var debounceWorkItem: DispatchWorkItem?
    @State private var userInteracted = false
    
    // MARK: - Private constants
    private let calendar = Calendar.current
    
    init(settingVModel: SettingViewModel, historyVModel: HistoryViewModel, weekStart: WeekStart, modelContext: ModelContext,colorScheme: ColorScheme, selectedDay: Binding<EasyStride?>) {
        self.settingVModel = settingVModel
        self.historyVModel = historyVModel
        self.weekStart = weekStart
        self.modelContext = modelContext
        self.colorScheme = colorScheme
        self._selectedDay = selectedDay
    }
    
    var body: some View {
        ZStack {
            
            if settingVModel.isAutoScrollEnabled {
                GeometryReader { geometry in
                    VStack(spacing: AppConstants.Spacing.small) {
                        TabView(selection: $currentDaySetIndex) {
                            ForEach(cachedDaySets.indices, id: \.self) { index in
                                AutoScrollWeekView(
                                    showSheet: $showSheet,
                                    selectedDay: $selectedDay,
                                    activities: activities,
                                    routines: routines,
                                    days: cachedDaySets[index],
                                    enableVibration: settingVModel.inAppHaptics,
                                    onDayTapped: autoScrollManager.pause
                                )
                                .tag(index)
                            }
                        }
                        .tabViewStyle(.page(indexDisplayMode: .never))
                        .frame(height: geometry.size.height * 0.26)
                        .offset(y: selectedDay == nil ? (geometry.size.height / 2 - geometry.size.height * 0.2) : 0)
                        .animation(.easeInOut, value: selectedDay)
                        if selectedDay != nil {
                            WeeklyViewActivitySheet(settingVModel: settingVModel, selectedDay: $selectedDay, modelContext: modelContext, weekStart: weekStart) {
                                autoScrollManager.toggle()
                            }
                            .padding(.horizontal)
                        }
                    }
                    .overlay(alignment: .bottomTrailing) {
                        closeSheet()
                    }
                    .padding(.top, AppConstants.Spacing.medium)
                    .frame(maxHeight: .infinity, alignment: .top)
                    .onAppear {
                        prepareCachedDays()
                        if selectedDay == nil {
                            autoScrollManager.start {
                                updateDaySetIndex()
                            }
                        }
                    }
                    .onDisappear {
                        autoScrollManager.stop()
                    }
                }
                
            } else {
                VStack(spacing: AppConstants.Spacing.small) {
                    HStack {
                        ForEach(getCurrentWeekDays(), id: \.id) { day in
                            NonAutoScrollWeekView(
                                showSheet: $showSheet,
                                selectedDay: $selectedDay,
                                activities: activities,
                                routines: routines,
                                day: day,
                                enableVibration: settingVModel.inAppHaptics
                            )
                            
                            .onTapGesture {
                                if settingVModel.inAppHaptics {
                                    triggerVibration(for: .impactOccurred)
                                }
                                selectedDay = day
                            }
                            
                        }
                    }
                    WeeklyViewActivitySheet(settingVModel: settingVModel, selectedDay: $selectedDay, modelContext: modelContext, weekStart: weekStart) {
                        autoScrollManager.pause()
                    }
                    .onDisappear {
                        autoScrollManager.stop()
                        selectedDay = nil
                    }
                    .onAppear {
                        if selectedDay != nil {
                            autoScrollManager.stop()
                        }
                    }
                }
                .padding(.top, AppConstants.Spacing.medium)
                .padding(.horizontal)
            }
        }
        .onAppear {
            fetchWeekData()
        }
        .onDisappear {
            print(" InfiniteWeeklyView disappeared")
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSManagedObjectContextObjectsDidChange)) { notification in
            handleSwiftDataChanges(notification: notification)
        }
        
    }
    
    /// Handles selection logic with optimized animations
    private func selectDay(_ day: EasyStride) {
        guard selectedDay != day else { return } // Prevents unnecessary updates
        if settingVModel.inAppHaptics {
            triggerVibration(for: .impactOccurred)
        }
        selectedDay = day
        showSheet.toggle()
        autoScrollManager.pause()
    }
    private func closeSheet() ->  some View {
        ZStack {
            if selectedDay != nil {
                if #available(iOS 20.6, *) {
                    Button {
                        if settingVModel.inAppHaptics {
                            triggerVibration(for: .impactOccurred)
                        }
                        selectedDay = nil
                        autoScrollManager.start {
                            updateDaySetIndex()
                        }
                    } label: {
                        SubHeaderIconView(iconName: AppConstants.IconNames.exitXmark, color:  settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black)
                            .padding()
                            .modifier(GlassEffectIfAvailableModifier(color: .clear))
                    }
                    .padding()
                } else {
                    Button {
                        if settingVModel.inAppHaptics {
                            triggerVibration(for: .impactOccurred)
                        }
                        selectedDay = nil
                        autoScrollManager.start {
                            updateDaySetIndex()
                        }
                    } label: {
                        SubHeaderIconView(iconName: AppConstants.IconNames.exitXmark, color: settingVModel.selectedAccentColor)
                    }
                    .padding()
                }
            }
        }
    }

    // MARK: - Fetch Data
    private func fetchWeekData() {
        let routinesDescriptor = FetchDescriptor<RoutineDataModel>(
            predicate: RoutineDataModel.returnAllRoutines(),
            sortBy: [SortDescriptor(\.startDate, order: .forward)]
        )
        let activitiesDescriptor = FetchDescriptor<ActivityTaskModel>(
            predicate: ActivityTaskModel.returnWeekActivities(for: weekStart),
            sortBy: [SortDescriptor(\.startDate, order: .forward)]
        )
        let easyStrideDescriptor = FetchDescriptor<EasyStride>(
            predicate: EasyStride.currentWeekPredicate(for: weekStart),
            sortBy: [SortDescriptor(\.date, order: .forward)]
        )
        do {
            activities = try modelContext.fetch(activitiesDescriptor)
            routines = try modelContext.fetch(routinesDescriptor)
            days = try modelContext.fetch(easyStrideDescriptor)
        } catch {
            print("Failed to fetch data: \(error.localizedDescription)")
        }
    }
    
    // MARK: - SwiftData Changes
    private func handleSwiftDataChanges(notification: Notification) {
        guard let userInfo = notification.userInfo else { return }
        let inserted = userInfo[NSInsertedObjectsKey] as? Set<NSManagedObject> ?? []
        let updated = userInfo[NSUpdatedObjectsKey] as? Set<NSManagedObject> ?? []
        let allChanges = inserted.union(updated)
        let relevantChange = allChanges.contains { $0.entity.name == "ActivityTaskModel" }
        
        if relevantChange {
            debounceWorkItem?.cancel()
            let workItem = DispatchWorkItem {
                fetchWeekData()
                prepareCachedDays()
            }
            debounceWorkItem = workItem
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3, execute: workItem)
        }
    }
    
    // MARK: - Cached Day Groups for Auto-Scroll
    private func prepareCachedDays() {
        let currentWeek = getCurrentWeekDays()
        cachedDaySets = stride(from: 0, to: currentWeek.count, by: 3).map {
            Array(currentWeek[$0..<min($0 + 3, currentWeek.count)])
        }
    }
    
    private func getCurrentWeekDays() -> [EasyStride] {
        let startOfWeek = getStartOfWeek()
        return (0..<7).map { offset in
            let date = calendar.date(byAdding: .day, value: offset, to: startOfWeek)!
            return days.first(where: { calendar.isDate($0.date, inSameDayAs: date) }) ??
            EasyStride(date: date,
                       dayOfMonth: calendar.component(.day, from: date),
                       status: Status.none,
                       dateMarked: date)
        }
    }
    
    private func getStartOfWeek() -> Date {
        var calendar = Calendar.current
        calendar.firstWeekday = (weekStart == .sunday) ? 1 : 2
        return calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
    }
    
    private func updateDaySetIndex() {
        guard !cachedDaySets.isEmpty else { return }
        withAnimation {
            currentDaySetIndex = (currentDaySetIndex + 1) % cachedDaySets.count
        }
    }
}

#Preview {
    // Create a mock in-memory model container
    let container = try! ModelContainer(
        for: ActivityTaskModel.self, EasyStride.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    
    // Create a mock EasyStride for the current day
    let mockDay = EasyStride(
        date: Date(),
        dayOfMonth: Calendar.current.component(.day, from: Date()),
        status: .neutral,
        dateMarked: Date()
    )
    // Create mock view models
    let settingVM = SettingViewModel()
    let mainVM = MainViewModel()
    let historyVM = HistoryViewModel()
        InfiniteWeeklyView(settingVModel: settingVM, historyVModel: historyVM, weekStart: .sunday, modelContext: container.mainContext, colorScheme: .dark, selectedDay: .constant(mockDay))
}
