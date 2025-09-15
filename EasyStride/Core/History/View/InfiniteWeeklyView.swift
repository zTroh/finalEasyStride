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
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    
    // MARK: - SwiftData Queries
    @Query  var activities: [ActivityTaskModel]
    @Query  var routines: [RoutineDataModel]
    @Query  var days: [EasyStride]
    
    // MARK: - Bindings
    @Binding var selectedDay: EasyStride?
    @Binding var weekStart: WeekStart
    
    // MARK: - External Dependencies
    var modelContext: ModelContext
    var colorScheme: ColorScheme
    
    // MARK: - State
    @State private var showSheet: Bool = false
    @State private var currentDaySetIndex: Int = 0
    @State private var autoScrollManager = AutoScrollManager()
    //    @State private var debounceWorkItem: DispatchWorkItem?
    @State private var userInteracted = false
    @State private var cachedDaySets: [[EasyStride]] = []
    
    // MARK: - Private constants
    private let calendar = Calendar.current
    
    init(weekStart: Binding<WeekStart>, modelContext: ModelContext,colorScheme: ColorScheme, selectedDay: Binding<EasyStride?>) {
        self._days = Query(filter:  EasyStride.currentWeekPredicate(for: weekStart.wrappedValue), animation: .bouncy)
        self._routines = Query(filter: RoutineDataModel.returnAllRoutines(), animation: .bouncy)
        self._activities = Query(
            filter:  ActivityTaskModel
                .returnWeekActivities(for: weekStart.wrappedValue),
            animation: .bouncy
        )
        self._weekStart = weekStart
        self.modelContext = modelContext
        self.colorScheme = colorScheme
        self._selectedDay = selectedDay
        self.prepareCachedDays()
    }
    
    var body: some View {
        ZStack {
            
            if settingVModel.isAutoScrollEnabled {
                GeometryReader { geometry in
                    let overlayAlignment: Alignment = {
						if #available(iOS 26.0, *) {
                            return .bottomLeading
                        } else {
                            return .bottomTrailing
                        }
                    }()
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
                        }
                    }
                    .overlay(
                        closeSheet(),
                        alignment: overlayAlignment
                    )
                    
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
                        autoScrollManager.stop()
                    }
                }
                .padding(.top, AppConstants.Spacing.medium)
            }
        }
    }
    
    private func closeSheet() -> some View {
        if selectedDay != nil {
			if #available(iOS 26.0, *) {
                return AnyView(
Button {
                    if settingVModel.inAppHaptics {
                        triggerVibration(for: .impactOccurred)
                    }
                    selectedDay = nil
                    autoScrollManager.start {
                        updateDaySetIndex()
                    }
                } label: {
					SubHeaderIconView(
						iconName: AppConstants.IconNames.exitXmark,
						color:  getTextColor(
							for: settingVModel.changeBackgroundColorOnSwipe ?
							settingVModel.backgroundColorf : settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black
						)
					)
                        .padding()
                        .modifier(GlassEffectIfAvailableModifier(color: .clear))
                }
                .padding())
            } else {
                return AnyView(Button {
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
                .padding())
            }
        }
        return AnyView(EmptyView())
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
    
    private func prepareCachedDays() {
        let currentWeek = getCurrentWeekDays()
        cachedDaySets = stride(from: 0, to: currentWeek.count, by: 3).map {
            Array(currentWeek[$0..<min($0 + 3, currentWeek.count)])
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
    let mainVM = MainViewModel()
    InfiniteWeeklyView(
        weekStart: .constant(.sunday),
        modelContext: container.mainContext,
        colorScheme: .dark,
        selectedDay: .constant(mockDay)
    )
}

