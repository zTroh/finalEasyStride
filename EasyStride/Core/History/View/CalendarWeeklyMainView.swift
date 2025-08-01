//
//  CalendarWeeklyMainView.swift
//  EasyStride
//
//  Created by Zlanny on 4/26/25.
//

import SwiftUI
import Foundation
import SwiftData
import CoreData

struct CalendarWeeklyMainView: View {
    
    // MARK: - Bindings
    @Bindable var mainVModel: MainViewModel
    @Bindable var settingVModel: SettingViewModel
    @Bindable var historyVModel: HistoryViewModel
    @Binding var path: [CalendarNavigationPage]
    
    // MARK: - Properties
    var colorScheme: ColorScheme
    var modelContext: ModelContext
    
    // MARK: - State
    @State private var showTaskViewSheet = false
    
    var body: some View {
        // Background gradient or animation
        if shouldShowDarkBackground {
            BackgroundColor()
        }
        InfiniteWeeklyView(settingVModel: settingVModel, historyVModel: historyVModel, weekStart: historyVModel.weekStart, modelContext: modelContext, colorScheme: colorScheme,
                           selectedDay: Binding(
                            get: { historyVModel.selectedDay },
                            set: { historyVModel.selectedDay = $0})
                           
        )
        
        .sheet(isPresented: $showTaskViewSheet) {
            TodayTasksView(mainVModel: mainVModel, settingVModel: settingVModel, historyVModel: historyVModel, colorScheme: colorScheme, modelContext: modelContext)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            
            ToolbarItem(placement: .navigationBarTrailing) {
                HapticToolbarButton(iconView: {
                    HeaderIconView(
                        iconName: AppConstants.IconNames.CreateActivitePlusIcon,
                        color: settingVModel.selectedAccentColor
                    )
                }) {
                    showTaskViewSheet.toggle()
                }
            } // END OF TOOLBARITEM
            ToolbarItem(placement: .principal) {
                CalendarNavePageView(enableVibration: settingVModel.inAppHaptics,currentPage: .week, color: settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black){ selected in
                    if selected == .month {
                        withAnimation {
                            path.append(.month)
                        }
                    }
                }
            }
        } // END OF TOOLBAR CONTAINER
    }
    var shouldShowDarkBackground: Bool {
        if settingVModel.selectedBackgroundColor == .system {
            return colorScheme == .dark
        } else {
            return settingVModel.backgroundColor() == .dark
        }
    }
    
}

//#Preview {
//    CalendarWeeklyMainView(path: [.week])
//}

// InfiniteWeeklyView.swift
import SwiftUI
import SwiftData

struct InfiniteWeeklyView: View {
    // MARK: - Bindings
    @Bindable var settingVModel: SettingViewModel
    @Bindable var historyVModel: HistoryViewModel
    @Binding var selectedDay: EasyStride?

    // MARK: - Properties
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
        GeometryReader { geometry in
            VStack(spacing: AppConstants.Spacing.small) {
                if settingVModel.isAutoScrollEnabled {
                    TabView(selection: $currentDaySetIndex) {
                        ForEach(cachedDaySets.indices, id: \.self) { index in
                            WeekView(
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
                } else {
                    // Display all 7 days in one horizontal row
                    HStack(spacing: AppConstants.Spacing.small) {
                        ForEach(getCurrentWeekDays(), id: \.id) { day in
                            VStack {
                                dayOfWeekShort(day: day,selectedDay: selectedDay, textColor: textColor(day: day) )
                                WeekView(
                                    showSheet: $showSheet,
                                    selectedDay: $selectedDay,
                                    activities: activities,
                                    routines: routines,
                                    days: [day],
                                    enableVibration: settingVModel.inAppHaptics,
                                    isAutoScrollEnabled: false,
                                    onDayTapped: autoScrollManager.pause
                                )
                                .onAppear {
                                    if day.isToday {
                                        selectedDay = day
                                    }
                                }
                            }
                            .onTapGesture {
                                if settingVModel.inAppHaptics {
                                    triggerVibration(for: .impactOccurred)
                                }
                                selectedDay = day
                            }
                            
                        }
                    }
                    .frame(width: geometry.size.width)
                    .padding(.top, AppConstants.Padding.medium)
                    
                }
                if !settingVModel.isAutoScrollEnabled {
                    VStack(spacing: 0) {
                        Divider()
                        WeeklyViewActivitySheet(settingVModel: settingVModel, selectedDay: $selectedDay, modelContext: modelContext, weekStart: weekStart) {
                            autoScrollManager.toggle()
                        }
                    }
                } else if selectedDay != nil {
                    VStack(spacing: 0) {
                        Divider()
                        WeeklyViewActivitySheet(settingVModel: settingVModel, selectedDay: $selectedDay, modelContext: modelContext, weekStart: weekStart) {
                            autoScrollManager.toggle()
                        }
                        .overlay(alignment: .topTrailing) {
                            Button {
                                if settingVModel.inAppHaptics {
                                    triggerVibration(for: .impactOccurred)
                                }
                                selectedDay = nil
                                autoScrollManager.toggle()
                            } label: {
                                SubHeaderIconView(iconName: AppConstants.IconNames.exitXmark, color: settingVModel.selectedAccentColor)
                            }
                            .padding()
                        }
                    }
                }

            }
            .frame(maxHeight: .infinity, alignment: .top)
            .onAppear {
                fetchWeekData()
                prepareCachedDays()
                if selectedDay == nil && settingVModel.isAutoScrollEnabled {
                    autoScrollManager.start {
                        updateDaySetIndex()
                    }
                }
            }
            .onDisappear {
                autoScrollManager.stop()
            }
            .onChange(of: settingVModel.isAutoScrollEnabled) {
                if settingVModel.isAutoScrollEnabled {
                    autoScrollManager.start {
                        updateDaySetIndex()
                    }
                } else {
                    autoScrollManager.stop()
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .NSManagedObjectContextObjectsDidChange)) { notification in
                handleSwiftDataChanges(notification: notification)
            }

        }
    }
    
    /// Displays the abbreviated day of the week ("Mon", "Tue", etc.)
    private func dayOfWeekShort(day: EasyStride,selectedDay: EasyStride?, textColor: Color ) -> some View {
        ScalableTextView(
            bold: true,
            text: day.dayOfWeekShort,
            baseFontSize: 20,
            sizeMultiplier: 1.0,
            maxFontSize: 21
        )
        .foregroundStyle(selectedDay == day || day.isToday ? settingVModel.selectedAccentColor : textColor)
    }
    /// Dynamic text color depending on the theme, weekend, or today
    private func textColor(day: EasyStride) -> Color {
        if day.isToday {
            return .red
        } else if isDateOder(firstDate: day.date) && day.isWeekend {
            return .red
        } else if isDateOder(firstDate: day.date) {
            return .gray
        } else if day.isWeekend {
            return .red
        }
        return settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black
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


// MARK: - WeekView
struct WeekView: View {
    @Binding var showSheet: Bool
    @Binding var selectedDay: EasyStride?
    let activities: [ActivityTaskModel]
    let routines: [RoutineDataModel]
    let days: [EasyStride]
    var enableVibration: Bool
    var isAutoScrollEnabled: Bool = true
    var onDayTapped: (() -> Void)? = nil
    
    var body: some View {
        if isAutoScrollEnabled {
            HStack() {
                ForEach(days, id: \.self) { dayModel in
                    WeekDayView(day: dayModel, selectedDay: $selectedDay,activities: activities, routines: routines) {
                        selectDay(dayModel)
                    }
                    
                }
            }

        } else {
            if let day = days.first {
                MonthlyDayView(day: day, selectedDay: $selectedDay, routines: routines, activities: activities)
            }
        }
    }
    
    /// Handles selection logic with optimized animations
    private func selectDay(_ day: EasyStride) {
        guard selectedDay != day else { return } // Prevents unnecessary updates
        if enableVibration {
            triggerVibration(for: .impactOccurred)
        }
        selectedDay = day
        showSheet.toggle()
        onDayTapped?()
    }
}

fileprivate struct WeeklyViewActivitySheet: View {
    @Query var allActivities: [ActivityTaskModel] // ✅ Directly uses @Query for real-time updates
    @Query var allDefaultRoutines: [RoutineDataModel]
    
    // MARK: - Bindings
    @Bindable var settingVModel: SettingViewModel
    @Binding var selectedDay: EasyStride?
    
    // MARK: - Properties
    var modelContext: ModelContext
    var weekStart: WeekStart
    
    @State private var reminders: [ActivityTaskModel] = []
    @State private var routines: [ActivityTaskModel] = []
    @State private var regularActivities: [ActivityTaskModel] = []
    @State private var defaultRoutines: [RoutineDataModel] = []
    @State private var viewState: ActivityViewState = .loading
    
    var callback: () -> Void
    
    init(settingVModel: SettingViewModel, selectedDay: Binding<EasyStride?>, modelContext: ModelContext, weekStart: WeekStart, callback: @escaping () -> Void) {
        self._allActivities = Query(filter: ActivityTaskModel.returnWeekActivities(for: weekStart))
        self._allDefaultRoutines =  Query(filter: RoutineDataModel.returnAllRoutines())
        self.settingVModel = settingVModel
        self._selectedDay = selectedDay
        self.modelContext = modelContext
        self.weekStart = weekStart
        self.callback = callback
    }
    
    var body: some View {
        ZStack {
            switch viewState {
            case .loading:
                ProgressView("Loading activities...")
                    .progressViewStyle(CircularProgressViewStyle())
            case .empty:
                Spacer()
                ContentUnavailableView("No activities \(selectedDay?.date.formatMonthDay() ?? "")",
                                       systemImage: "tray.and.arrow.down.fill",
                                       description: Text("Tap to hide sheet")).foregroundStyle(settingVModel.selectedAccentColor)
                    .onTapGesture {
                        if settingVModel.inAppHaptics {
                            triggerVibration(for: .impactOccurred)
                        }
                        selectedDay = nil
                        callback()
                    }
                
            case .loaded:
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 10) {
                        if !reminders.isEmpty {
                            CalendarActivitySectionView(title: "Reminders", activities: reminders, type: .reminder, date: selectedDay?.date, color: settingVModel.selectedAccentColor, calendarNagivationPage: .week)
                        }
                        VStack(spacing: 0) {
                            if !routines.isEmpty {
                                CalendarActivitySectionView(title: "Routines", activities: routines, type: .routine, date: selectedDay?.date,color: settingVModel.selectedAccentColor, calendarNagivationPage: .week)
                                
                            }
                            if !defaultRoutines.isEmpty {
                                CalendarDefaultSectionView(title: "Routines", activities: defaultRoutines, date: selectedDay?.date, color: settingVModel.selectedAccentColor, showTitle: routines.isEmpty)
                            }
                        }
                        if !regularActivities.isEmpty {
                            CalendarActivitySectionView(title: "Spontaneous activities", activities: regularActivities, type: .today, date: selectedDay?.date,color: settingVModel.selectedAccentColor,calendarNagivationPage: .week)
                        }
                    }
                    .padding()
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear(perform: fetchData)
        .onChange(of: selectedDay) { _, _ in fetchData() }  // ✅ Reload when selectedDay changes
        .onChange(of: allActivities) { _, _ in fetchData() } // ✅ Reload when new items are added instantly
    }
    
    // MARK: - Fetch All Activity Types
    @MainActor
    private func fetchData() {
        guard let selectedDate = selectedDay?.date else {
            clearActivities()
            return
        }
        
        viewState = .loading
        let calendar = Calendar.current
        let weekdayString = "\(calendar.component(.weekday, from: selectedDate))"
        let selectedDayStart = calendar.startOfDay(for: selectedDate)
        
        // ✅ Filter reminders
        reminders = allActivities.filter {
            calendar.isDate($0.startDate, inSameDayAs: selectedDate) &&
            $0.isDeleted == false &&
            $0.taskType == .reminder
        }
        
        // ✅ Filter actual routines (ActivityTaskModel type == .routine)
        routines = allActivities.filter {
            $0.isDeleted == false &&
            $0.taskType == .routine &&
            calendar.isDate(calendar.startOfDay(for: $0.startDate), inSameDayAs: selectedDayStart)
        }
        
        // ✅ Filter spontaneous/regular activities
        regularActivities = allActivities.filter {
            $0.isDeleted == false &&
            $0.regular == true &&
            calendar.isDate($0.startDate, inSameDayAs: selectedDate)
        }
        .sorted { ($0.complationTime ?? .distantPast) < ($1.complationTime ?? .distantPast) }
        
        // ✅ Filter default routines: only show if valid and not already in scheduled list
        defaultRoutines = allDefaultRoutines.filter { routine in
            let start = calendar.startOfDay(for: routine.startDate)
            let end = calendar.startOfDay(for: routine.endDate ?? .distantFuture)
            let isInRange = selectedDayStart >= start && selectedDayStart <= end
            let matchesWeekday = routine.selectedDays.contains(weekdayString)
            return isInRange && matchesWeekday
        }
        .filter { defaultRoutine in
            !routines.contains(where: { $0.activityText == defaultRoutine.activityText })
        }
        
        // ✅ Set UI state
        viewState = (
            reminders.isEmpty &&
            routines.isEmpty &&
            regularActivities.isEmpty &&
            defaultRoutines.isEmpty
        ) ? .empty : .loaded
    }
    
    // MARK: - Reset View State
    private func clearActivities() {
        reminders = []
        routines = []
        regularActivities = []
        defaultRoutines = []
        viewState = .empty
    }
}
