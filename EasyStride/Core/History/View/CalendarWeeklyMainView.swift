//
//  CalendarWeeklyMainView.swift
//  EasyStride
//
//  Created by Zlanny on 4/26/25.
//

import SwiftUI
import SwiftData

struct CalendarWeeklyMainView: View {
    @State private var historyVModel = HistoryViewModel()
    @State private var showTaskViewSheet = false
    @Binding var path: [CalendarNavigationPage]
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    var body: some View {
        VStack(spacing: AppConstants.Spacing.small) {
            CalendarNavePageView(currentPage: .week){ selected in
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
struct InfiniteWeeklyView: View {
    // MARK: - Bindings
    @Binding var weekStart: WeekStart
    @Binding var selectedDay: EasyStride?

    // MARK: - Stored Properties
    private let currentWeekStart: WeekStart

    // MARK: - SwiftData Query
    @Query private var days: [EasyStride]

    // MARK: - UI State
    @State private var showSheet: Bool = false
    @State private var currentDaySetIndex: Int = 0
    @State private var autoScrollManager = AutoScrollManager()
    @State private var cachedDaySets: [[EasyStride]] = []

    // Access Environment for styling
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel

    // MARK: - Init
    init(weekStart: Binding<WeekStart>, selectedDay: Binding<EasyStride?>) {
        self._weekStart = weekStart
        self._selectedDay = selectedDay
        self.currentWeekStart = weekStart.wrappedValue
        self._days = Query(filter: EasyStride.currentWeekPredicate(weekStart: weekStart.wrappedValue))
    }

    // MARK: - Body
    var body: some View {
        GeometryReader { geometry in
            VStack {
                TabView(selection: $currentDaySetIndex) {
                    ForEach(cachedDaySets.indices, id: \.self) { index in
                        WeekView(
                            showSheet: $showSheet,
                            selectedDay: $selectedDay,
                            days: cachedDaySets[index],
                            onDayTapped: autoScrollManager.pause
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .frame(height: geometry.size.height * 0.26)
                .offset(y: selectedDay == nil ? (geometry.size.height / 2 - geometry.size.height * 0.2) : 0)
                .animation(.easeInOut, value: selectedDay)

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
                            SubHeaderIconView(
                                iconName: AppConstants.IconNames.exitXmark,
                                color: settingVModel.selectedAccentColor
                            )
                        }
                        .padding()
                    }
                }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .onAppear {
                cachedDaySets = generateDaySets()
                autoScrollManager.start {
                    updateDaySetIndex()
                }
            }
            .onDisappear {
                autoScrollManager.stop()
            }
        }
    }

    // MARK: - Helper Methods

    /// Generates weekly day sets by grouping 3 days at a time
    private func generateDaySets() -> [[EasyStride]] {
        let currentWeek = getCurrentWeekDays()
        guard !currentWeek.isEmpty else { return [] }
        return stride(from: 0, to: currentWeek.count, by: 3).map {
            Array(currentWeek[$0..<min($0 + 3, currentWeek.count)])
        }
    }

    /// Retrieves the current week's days
    private func getCurrentWeekDays() -> [EasyStride] {
        let startOfWeek = getStartOfWeek()
        return (0..<7).map { offset -> EasyStride in
            let date = Calendar.current.date(byAdding: .day, value: offset, to: startOfWeek)!
            return days.first(where: { $0.date.formatMonthDayYear() == date.formatMonthDayYear() }) ??
                EasyStride(
                    date: date,
                    dayOfMonth: Calendar.current.component(.day, from: date),
                    status: Status.none,
                    dateMarked: date
                )
        }
    }

    /// Returns the start date of the current week
    private func getStartOfWeek() -> Date {
        var calendar = Calendar.current
        calendar.firstWeekday = (currentWeekStart == .sunday) ? 1 : 2
        return calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
    }

    /// Updates the current day set index safely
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
    
    let days: [EasyStride]
    var onDayTapped: (() -> Void)? = nil
    
    var body: some View {
        HStack(spacing: AppConstants.Spacing.medium) {
            ForEach(days, id: \.self) { dayModel in
                WeekDayView(day: dayModel, selectedDay: $selectedDay) {
                    selectDay(dayModel)
                }
            }
        }
        .padding(.horizontal)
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

