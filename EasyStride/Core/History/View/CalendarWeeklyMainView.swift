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
    @State private var historyVModel = HistoryViewModel()
    @State private var showTaskViewSheet = false
    @Binding var path: [CalendarNavigationPage]
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    var body: some View {
        VStack(spacing: AppConstants.Spacing.small) {
            CalendarNavePageView(currentPage: .week, color: settingVModel.backgroundColor() == .dark ? Color.white : Color.black){ selected in
                if selected == .month {
                    withAnimation {
                        path.append(.month)
                    }
                }
            }
            InfiniteWeeklyView(
                weekStart: $historyVModel.weekStart,
                selectedDay: $historyVModel.selectedDay
            )
        }
        .sheet(isPresented: $showTaskViewSheet) {
            TodayTasksView()
        }
        .overlay(
            CreateAllActivitiesView(displayReminder: $showTaskViewSheet, color: settingVModel.selectedAccentColor)
                .padding()
            ,
            alignment: .bottomTrailing
        )
    }
}

//#Preview {
//    CalendarWeeklyMainView(path: [.week])
//}

// MARK: - InfiniteWeeklyView
/// Displays a dynamically scrolling weekly calendar view with auto-scroll and activity markers.
/// Fully optimized for SwiftData, memory, and real-time updates.
struct InfiniteWeeklyView: View {
    // MARK: - Bindings
    @Binding var weekStart: WeekStart
    @Binding var selectedDay: EasyStride?

    // MARK: - State
    @State private var days: [EasyStride] = []                     // All EasyStride for the current week
    @State private var activities: [ActivityTaskModel] = []        // Activities (routines/reminders) for current week
    @State private var routines: [RoutineDataModel] = []
    @State private var showSheet: Bool = false                     // Controls WeeklyViewActivitySheet visibility
    @State private var currentDaySetIndex: Int = 0                 // Tracks current TabView index
    @State private var autoScrollManager = AutoScrollManager()     // Controls auto-scrolling between sets
    @State private var cachedDaySets: [[EasyStride]] = []          // Groups of 3 days for TabView pages
    @State private var debounceWorkItem: DispatchWorkItem?         // Debounces rapid SwiftData changes

    // MARK: - Environment
    @Environment(\.modelContext) private var modelContext
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel

    // MARK: - Private constants
    private let calendar = Calendar.current

    // MARK: - Init
    init(weekStart: Binding<WeekStart>, selectedDay: Binding<EasyStride?>) {
        self._weekStart = weekStart
        self._selectedDay = selectedDay
    }
    var body: some View {
        GeometryReader { geometry in
            VStack {
                TabView(selection: $currentDaySetIndex) {
                    ForEach(cachedDaySets.indices, id: \.self) { index in
                        WeekView(
                            showSheet: $showSheet,
                            selectedDay: $selectedDay,
                            activities: activities,
                            routines: routines,
                            days: cachedDaySets[index],
                            onDayTapped: autoScrollManager.pause
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: geometry.size.height * 0.26)
                .offset(y: selectedDay == nil ? (geometry.size.height / 2 - geometry.size.height * 0.2) : 0)
                .animation(.easeInOut, value: selectedDay)

                // Show the sheet when a day is selected
                if selectedDay != nil {
                    Divider()
                    WeeklyViewActivitySheet(selectedDay: $selectedDay) {
                        autoScrollManager.toggle()
                    }
                    .overlay(alignment: .topTrailing) {
                        Button {
                            selectedDay = nil
                            triggerVibration(for: .impactOccurred)
                        } label: {
                            SubHeaderIconView(iconName: AppConstants.IconNames.exitXmark, color: settingVModel.selectedAccentColor)
                        }
                        .padding()
                    }
                }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .onAppear {
                fetchWeekData()
                prepareCachedDays()
                if selectedDay == nil {
                    autoScrollManager.start {
                        updateDaySetIndex()
                    }
                }
            }
            // ✅ SwiftData listener: Refresh when activities change
            .onReceive(NotificationCenter.default.publisher(for: .NSManagedObjectContextObjectsDidChange)) { notification in
                handleSwiftDataChanges(notification: notification)
            }            // ✅ Listen for changes in the SwiftData database (specifically inserts and updates)
            .onDisappear {
                autoScrollManager.stop()
            }
        }
    }

    // MARK: - Fetch Activities and EasyStride Together
    private func fetchWeekData() {
        // --- Fetch Routines () ---
        let routinesDescriptor = FetchDescriptor<RoutineDataModel>(
            predicate: RoutineDataModel.returnAllRoutines(),
            sortBy: [SortDescriptor(\.startDate, order: .forward)]
        )
        // --- Fetch Activities (reminders/routines) ---
        let activitiesDescriptor = FetchDescriptor<ActivityTaskModel>(
            predicate: ActivityTaskModel.returnWeekActivities(for: weekStart),
            sortBy: [SortDescriptor(\.startDate, order: .forward)]
        )

        // --- Fetch EasyStride days ---
        let easyStrideDescriptor = FetchDescriptor<EasyStride>(
            predicate: EasyStride.currentWeekPredicate(for: weekStart),
            sortBy: [SortDescriptor(\.date, order: .forward)]
        )

        do {
            activities = try modelContext.fetch(activitiesDescriptor)
            routines = try modelContext.fetch(routinesDescriptor)
            days = try modelContext.fetch(easyStrideDescriptor)
        } catch {
            print("Failed to fetch activities or easystride: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Handle SwiftData Changes
    private func handleSwiftDataChanges(notification: Notification) {
        guard let userInfo = notification.userInfo else { return }

        let inserted = userInfo[NSInsertedObjectsKey] as? Set<NSManagedObject> ?? []
        let updated = userInfo[NSUpdatedObjectsKey] as? Set<NSManagedObject> ?? []
        let allChanges = inserted.union(updated)

        let relevantChange = allChanges.contains { object in
            object.entity.name == "ActivityTaskModel"
        }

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

    // MARK: - Prepare Cached Days
    private func prepareCachedDays() {
        let currentWeek = getCurrentWeekDays()
        cachedDaySets = stride(from: 0, to: currentWeek.count, by: 3).map {
            Array(currentWeek[$0..<min($0 + 3, currentWeek.count)])
        }
    }

    // MARK: - Generate the 7 days of current week
     private func getCurrentWeekDays() -> [EasyStride] {
         let startOfWeek = getStartOfWeek()

         return (0..<7).map { offset in
             let date = calendar.date(byAdding: .day, value: offset, to: startOfWeek)!

             // Look up existing EasyStride or create a fallback one
             return days.first(where: { calendar.isDate($0.date, inSameDayAs: date) }) ??
                 EasyStride(date: date,
                            dayOfMonth: calendar.component(.day, from: date),
                            status: Status.none,
                            dateMarked: date)
         }
     }


    // MARK: - Get the start of the week based on user settings
    private func getStartOfWeek() -> Date {
        var calendar = Calendar.current
        calendar.firstWeekday = (weekStart == .sunday) ? 1 : 2
        return calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
    }

    // MARK: - Auto scroll between day sets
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
    var onDayTapped: (() -> Void)? = nil
    
    var body: some View {
        HStack() {
            ForEach(days, id: \.self) { dayModel in
                WeekDayView(day: dayModel, selectedDay: $selectedDay,activities: activities, routines: routines) {
                    selectDay(dayModel)
                }
            }
        }
    }
    
    /// Handles selection logic with optimized animations
    private func selectDay(_ day: EasyStride) {
        guard selectedDay != day else { return } // Prevents unnecessary updates
        triggerVibration(for: .impactOccurred)
        selectedDay = day
        showSheet.toggle()
        onDayTapped?()
    }
}

fileprivate struct WeeklyViewActivitySheet: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var allActivities: [ActivityTaskModel] // ✅ Directly uses @Query for real-time updates
    @Query private var allDefaultRoutines: [RoutineDataModel]
    @Binding var selectedDay: EasyStride?
    
    @State private var reminders: [ActivityTaskModel] = []
    @State private var routines: [ActivityTaskModel] = []
    @State private var regularActivities: [ActivityTaskModel] = []
    @State private var defaultRoutines: [RoutineDataModel] = []
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @State private var viewState: ActivityViewState = .loading
    
    var callback: () -> Void
    
    var body: some View {
        ZStack {
            switch viewState {
            case .loading:
                ProgressView("Loading activities...")
                    .progressViewStyle(CircularProgressViewStyle())
            case .empty:
                Spacer()
                Button {
                    triggerVibration(for: .impactOccurred)
                    selectedDay = nil
                    callback()
                } label: {
                    ContentUnavailableView("No activities \(selectedDay?.date.formatMonthDay() ?? "")",
                                           systemImage: "tray.and.arrow.down.fill",
                                           description: Text("Tap to hide sheet"))
                }
                .foregroundStyle(settingVModel.selectedAccentColor)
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
                                CalendarDefaultSectionView(title: "Routines", activities: defaultRoutines, date: selectedDay?.date, color: settingVModel.selectedAccentColor, showTitle: routines.isEmpty, navPage: .week)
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
    
    // MARK: - Fetch Data with Live Updates
    @MainActor
    private func fetchData() {
        guard let selectedDate = selectedDay?.date else {
            clearActivities()
            return
        }
        
        viewState = .loading
        Task(priority: .userInitiated) {
            let calendar = Calendar.current
            let weekdayString = "\(calendar.component(.weekday, from: selectedDate))"
            
            // ✅ **Directly filter @Query to ensure real-time updates**
            let newReminders = allActivities.filter { activity in
                calendar.isDate(activity.startDate, inSameDayAs: selectedDate) &&
                !activity.isDeleted &&
                activity.taskType == .reminder
            }
            
            let selectedDay = calendar.startOfDay(for: selectedDate)
            
            let newRoutines = allActivities.filter { activity in
                guard
                    !activity.isDeleted,
                    activity.taskType == .routine
                else { return false }
                
                // ✅ Only match routines that *start* on the selected day (ignores weekday match)
                let routineStartDay = calendar.startOfDay(for: activity.startDate)
                return selectedDay == routineStartDay
            }
            
            let newDefaultRoutines = allDefaultRoutines.filter { activity in
                // ✅ Check if selected weekday (as string) is part of routine days
                let weekdayMatches = activity.selectedDays.contains(weekdayString)
                
                // ✅ Normalize selected date and routine's start/end dates (remove time)
                let calendar = Calendar.current
                let selectedDay = calendar.startOfDay(for: selectedDate)
                let start = calendar.startOfDay(for: activity.startDate)
                let end = calendar.startOfDay(for: activity.endDate ?? Date.distantFuture) // Use distantFuture if no end date
                // Get the start and end of the current day.
                
                // ✅ Check if selected date is within the valid range (inclusive)
                let isInRange = selectedDay >= start && selectedDay <= end
                
                return weekdayMatches && isInRange
            }
            
            
            let newRegular = allActivities.filter { activity in
                !activity.isDeleted &&
                activity.regular == true &&
                calendar.isDate(activity.startDate, inSameDayAs: selectedDate)
            }
                .sorted { ($0.complationTime ?? .distantPast) < ($1.complationTime ?? .distantPast) }
            
            await MainActor.run {
                // ✅ Step 1: Assign fresh values to these
                reminders = newReminders
                routines = newRoutines
                regularActivities = newRegular
                
                // ✅ Step 2: Build a set of activityText values from routines
                let routineTexts = Set(newRoutines.map { $0.activityText })
                
                // ✅ Step 3: Keep only default routines whose activityText is NOT already in routines
                defaultRoutines = newDefaultRoutines.filter { defaultItem in
                    !routineTexts.contains(defaultItem.activityText)
                }
                
                // ✅ Step 4: Set the view state
                viewState = (
                    reminders.isEmpty &&
                    routines.isEmpty &&
                    regularActivities.isEmpty &&
                    defaultRoutines.isEmpty
                ) ? .empty : .loaded
            }
            
            
        }
    }

    // MARK: - Clears Activities and Resets View State
    private func clearActivities() {
        reminders.removeAll()
        routines.removeAll()
        regularActivities.removeAll()
        viewState = .empty
    }
}

