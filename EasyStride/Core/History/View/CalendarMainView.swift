//
//  HistoryView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

import SwiftUI
import SwiftData
import NavigationTransitions


struct CalendarMainView: View {
    @Environment(HistoryViewModel.self) private var historyVModel: HistoryViewModel
    @State private var path: [CalendarNavigationPage] = []
    @State private var showTaskViewSheet = false
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Namespace private var namespace
    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                // Background gradient or animation
                if settingVModel.backgroundColor() == .dark {
                    BackgroundColor()
                }
                VStack(spacing: AppConstants.Spacing.small) {
                    CalendarWeeklyMainView(path: $path)
                }

            }
            .navigationDestination(for: CalendarNavigationPage.self) { page in
                if page == .month {
                    ZStack {
                        if settingVModel.backgroundColor() == .dark {
                            BackgroundColor()
                        }
                        VStack(spacing: AppConstants.Spacing.medium) {
                            CalendarNavePageView(currentPage: .month, color: settingVModel.backgroundColor() == .dark ? Color.white : Color.black){ selected in
                                if selected == .week {
                                    withAnimation {
                                        path.removeAll()
                                    }
                                }
                            }
                            VStack(spacing: AppConstants.Spacing.small) {
                                headerView()
                                
                                InfiniteMonthlyView(historyVModel: historyVModel)
                            }
                        }
                        .navigationBarBackButtonHidden(true)
                    }
                }
            }
        } .navigationTransition(.fade(.in))
        
    }
    
    @ViewBuilder
    private func headerView() -> some View {
        HStack {
            HeaderTitleView(title: historyVModel.headerTitle(navPage: .month), bold: true)
            Spacer()
            
            if historyVModel.currentMonthOffset != 0 {
                Button(action: resetOffsets) {
                    HStack(spacing: AppConstants.Spacing.small) {
                        if historyVModel.currentMonthOffset < 0 {
                            MidStringView(title: "Back", color: getTextColor(for: settingVModel.selectedAccentColor))
                                .padding(.leading)
                            HeaderIconView(iconName: "arrow.uturn.right.circle.fill", color: getTextColor(for: settingVModel.selectedAccentColor))
                        } else {
                            HeaderIconView(iconName: "arrow.uturn.backward.circle.fill", color: getTextColor(for: settingVModel.selectedAccentColor))
                            MidStringView(title: "Back", color: getTextColor(for: settingVModel.selectedAccentColor))
                                .padding(.trailing)
                        }
                    }
                    .padding(.horizontal, 4)
                    .padding(.vertical, 4)
                    .background(settingVModel.selectedAccentColor)
                    .clipShape(Capsule())
                }
                .transition(.move(edge: .trailing).combined(with: .opacity))
                .animation(.easeInOut, value: historyVModel.currentMonthOffset)
            }
        }
        .padding(.horizontal)
    }
    
    @ViewBuilder
    private func dayHeaderView() -> some View {
        HStack(spacing: 8) {
            ForEach(0..<7, id: \.self) { index in
                ScalableTextView(
                    bold: false,
                    text: historyVModel.dayName(index: index),
                    baseFontSize: 16,
                    sizeMultiplier: 1.0,
                    maxFontSize: 20
                )
                .frame(maxWidth: .infinity, maxHeight: 20)
                .foregroundColor(historyVModel.isWeekendDay(index: index) ? .red : settingVModel.backgroundColor() == .dark ? Color.white : Color.black)
            }
        }
        .padding([.horizontal])
    }
    
    private func resetOffsets() {
        withAnimation {
            triggerVibration(for: .impactOccurred)
            historyVModel.resetOffsets()
        }
    }
}

// MARK: - RoutineCacheItem
private struct ActivityCacheItem {
    let activities: [ActivityTaskModel]
    let timestamp: Date
}


// MARK: - InfiniteMonthlyView
struct InfiniteMonthlyView: View {

    @State var historyVModel: HistoryViewModel
    @State private var monthManager = MonthManager()
    @State private var showTaskViewSheet = false
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(\.modelContext) private var modelContext: ModelContext    // MARK: - Caching
    @State private var routines: [RoutineDataModel] = []
    @State private var activitiesCache: [Int: ActivityCacheItem] = [:] // [MonthOffset: RoutineCacheItem]
    @State private var isFetching = false
    private let maxCacheSize = 7
    
    var body: some View {
        VStack {
            dayHeaderView()
            TabView(selection: $historyVModel.currentMonthOffset) {
                ForEach(monthManager.months, id: \.self) { offset in
                    MonthView(monthOffset: offset, weekStart: historyVModel.weekStart, routines: routines, activities: avtivitiesForMonth(offset: offset))
                        .onAppear {
                            monthManager.handleMonthAppearance(offset: offset)
                            prefetchActivitiesIfNeeded(for: offset)
                                
                        }
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            .overlay(
                CreateAllActivitiesView(displayReminder: $showTaskViewSheet, color: settingVModel.selectedAccentColor)
                    .padding()
                ,
                alignment: .bottomTrailing
            )
           
            .sheet(isPresented: $showTaskViewSheet) {
                TodayTasksView()
            }
        }
    }
    @ViewBuilder
    private func dayHeaderView() -> some View {
        HStack(spacing: 8) {
            ForEach(0..<7, id: \.self) { index in
                ScalableTextView(
                    bold: false,
                    text: historyVModel.dayName(index: index),
                    baseFontSize: 16,
                    sizeMultiplier: 1.0,
                    maxFontSize: 20
                )
                .frame(maxWidth: .infinity, maxHeight: 20)
                .foregroundColor(historyVModel.isWeekendDay(index: index) ? .red : settingVModel.backgroundColor() == .dark ? Color.white : Color.black)
            }
        }
        .padding([.horizontal])
    }
    
    private func prefetchActivitiesIfNeeded(for offset: Int) {
        // ✅ Skip if cache is fresh
        if let cached = activitiesCache[offset], !isCacheStale(cached.timestamp) {
            return
        }

        // ✅ Prevent overlapping fetches
        guard !isFetching else { return }
        isFetching = true

        // ✅ Run in background using detached Task
        Task(priority: .background) {
            let calendar = Calendar.current
            guard let startOfMonth = calendar.date(byAdding: .month, value: offset, to: Date()) else {
                await MainActor.run { isFetching = false }
                return
            }

            let start = calendar.date(from: calendar.dateComponents([.year, .month], from: startOfMonth)) ?? Date()
            let end = calendar.date(byAdding: .month, value: 1, to: start) ?? Date()

            // Define SwiftData descriptors
            let activityDescriptor = FetchDescriptor<ActivityTaskModel>(
                predicate: #Predicate { $0.startDate >= start && $0.startDate < end && !$0.isDeleted },
                sortBy: [SortDescriptor(\.startDate)]
            )

            let routinesDescriptor = FetchDescriptor<RoutineDataModel>(
                predicate: #Predicate { !$0.isDeleted },
                sortBy: [SortDescriptor(\.startDate)]
            )

            do {
                // ✅ Perform SwiftData fetch on background thread
                let fetchedActivities = try  modelContext.fetch(activityDescriptor)
                let fetchedRoutines = try  modelContext.fetch(routinesDescriptor)

                let item = ActivityCacheItem(activities: fetchedActivities, timestamp: Date())

                // ✅ Safely update UI state from main thread
                await MainActor.run {
                    routines = fetchedRoutines
                    if activitiesCache.count >= maxCacheSize {
                        removeOldestCacheEntry()
                    }
                    activitiesCache[offset] = item
                    isFetching = false
                }
            } catch {
                await MainActor.run {
                    print("❌ Failed to fetch activities: \(error.localizedDescription)")
                    isFetching = false
                }
            }
        }
    }


    private func isCacheStale(_ timestamp: Date) -> Bool {
        Date().timeIntervalSince(timestamp) > 60 * 60 * 24 // older than 1 day
    }

    private func removeOldestCacheEntry() {
        if let oldestKey = activitiesCache.min(by: { $0.value.timestamp < $1.value.timestamp })?.key {
            activitiesCache.removeValue(forKey: oldestKey)
        }
    }
    private func avtivitiesForMonth(offset: Int) -> [ActivityTaskModel] {
        return activitiesCache[offset]?.activities ?? []
    }
    // MARK: - Helper Functions
    /// Returns the start of the current month (for the current date).
    func startOfCurrentMonth() -> Date {
        let calendar = Calendar.current
        return calendar.dateInterval(of: .month, for: Date())?.start ?? Date()
    }
    
    /// Calculates the number of days to pad at the beginning of the month grid,
    /// based on the first weekday of the given date.
    func startOfWeekDayForMonth(from firstDayOfMonth: Date) -> Int {
        let calendar = Calendar.current
        var weekday = calendar.component(.weekday, from: firstDayOfMonth) - 1
        if historyVModel.weekStart == .monday {
            // Adjust for Monday-first calendars.
            weekday = weekday == 0 ? 6 : weekday - 1
        }
        return weekday
    }

    
}


// MARK: - MonthView
struct MonthView: View {
    let monthOffset: Int
    let weekStart: WeekStart
    let routines: [RoutineDataModel]
    let activities: [ActivityTaskModel]
    @State private var selectedDay: EasyStride?
    
    // Live query that returns the saved day models (if any) for the given month.
    @Query private var days: [EasyStride]
    @State private var showSheet = true
    // MARK: - Initializer
    init(monthOffset: Int, weekStart: WeekStart, routines: [RoutineDataModel], activities: [ActivityTaskModel]) {
        self.monthOffset = monthOffset
        self.weekStart = weekStart
        self.routines = routines
        self.activities = activities
        // Query to fetch saved EasyStride objects for the month.
        self._days = Query(filter: EasyStride.filterList(monthOffset: monthOffset))
    }
    // MARK: - Static Helpers
    /// A static DateFormatter to avoid recreating one every time.
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()
    
    // MARK: - Computed Properties
    /// Returns an array of EasyStride objects representing every day in the month,
    /// including placeholder days for the first week padding.
    var daysInMonth: [EasyStride] {
        let calendar = Calendar.current
        
        // Safely calculate the start of the month based on the offset.
        guard let startOfMonth = calendar.date(byAdding: .month, value: monthOffset, to: startOfCurrentMonth()) else {
            return []
        }
        
        // Use the static date formatter to normalize dates.
        let formatter = MonthView.dateFormatter
        
        // Create a dictionary that maps a normalized date string to its saved EasyStride
        let savedDaysDict = Dictionary(uniqueKeysWithValues: days.compactMap { day in
            let key = formatter.string(from: day.date)
            return (key, day)
        })
        
        var monthDays: [EasyStride] = []
        
        // Get the range (1...N) of days in the current month.
        guard let range = calendar.range(of: .day, in: .month, for: startOfMonth) else {
            return monthDays
        }
        
        // Calculate the first day of the month (year-month-day only, no time).
        guard let firstDayOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: startOfMonth)) else {
            return monthDays
        }
        
        // Calculate the number of placeholder days before the first day of the month.
        let startOfWeekday = startOfWeekDayForMonth(from: firstDayOfMonth)
        for _ in 0..<startOfWeekday {
            // Append a dummy EasyStride object with nil dayOfMonth to represent empty cells.
            monthDays.append(EasyStride(date: Date(), dayOfMonth: nil, status: nil, dateMarked: nil))
        }
        
        // For each day in the current month range, use a saved EasyStride if available,
        // otherwise create a default one.
        for day in range {
            guard let date = calendar.date(byAdding: .day, value: day - 1, to: firstDayOfMonth) else { continue }
            let key = formatter.string(from: date)
            if let savedDay = savedDaysDict[key] {
                monthDays.append(savedDay)
            } else {
                monthDays.append(EasyStride(date: date, dayOfMonth: day, status: Status.none, dateMarked: date))
            }
        }
        return monthDays
    }
    
    // MARK: - Body
    var body: some View {
        VStack() {
            // Display the month grid with 7 columns (one for each day of the week).
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7)) {
                ForEach(daysInMonth, id: \.self) { dayModel in
                    MonthlyDayView(day: dayModel, selectedDay: $selectedDay, routines: routines, activities: activities)
                }
            }
            .padding(.horizontal)
            .frame(maxWidth: .infinity, alignment: .top)
            Spacer()
        }
        .customBottomSheet(isPresented: $showSheet, content: {
            MonthViewActivitySheet(monthOffset: monthOffset, selectedDay: $selectedDay)
        })
        .zIndex(999)
        
    }
    // MARK: - Helper Functions
    /// Returns the start of the current month (for the current date).
    func startOfCurrentMonth() -> Date {
        let calendar = Calendar.current
        return calendar.dateInterval(of: .month, for: Date())?.start ?? Date()
    }
    
    /// Calculates the number of days to pad at the beginning of the month grid,
    /// based on the first weekday of the given date.
    func startOfWeekDayForMonth(from firstDayOfMonth: Date) -> Int {
        let calendar = Calendar.current
        var weekday = calendar.component(.weekday, from: firstDayOfMonth) - 1
        if weekStart == .monday {
            // Adjust for Monday-first calendars.
            weekday = weekday == 0 ? 6 : weekday - 1
        }
        return weekday
    }
    
}


fileprivate struct HomeIcon: View {
    @Environment(\.dismiss) var dismiss
    var body: some View {
        Button {
            dismiss()
        } label: {
            HeaderIconView(iconName: AppConstants.IconNames.home)
        }
        
        ScalableImageView(imageName: AppConstants.IconNames.history, baseSize: 43, sizeMultiplier: 0.8, maxSize: 43)
            .foregroundColor(Color.white)
    }
}


#Preview {
    CalendarMainView()
}

// Custom shape that rounds specific corners
struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

// MARK: - MonthViewActivitySheet
fileprivate struct MonthViewActivitySheet: View {
    // MARK: Environment & Dependencies
    @Environment(\.modelContext) private var modelContext
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    // MARK: Input Parameters
    let monthOffset: Int
    @Binding var selectedDay: EasyStride?
    
    // MARK: Live Query
    @Query(sort: \ActivityTaskModel.complationTime) private var allActivities: [ActivityTaskModel] // ✅ Keep this for live updates
    @Query private var allDefaultRoutines: [RoutineDataModel]
    // MARK: Local State
    @State private var displayedActivities: [ActivityTaskModel] = [] // ✅ Holds fetched activities
    @State private var reminders: [ActivityTaskModel] = []
    @State private var routines: [ActivityTaskModel] = []
    @State private var activitiesWithNoTask: [ActivityTaskModel] = []
    @State private var defaultRoutines: [RoutineDataModel] = []
    @State private var isLoading: Bool = true
    
    // MARK: Computed Properties
    private var groupedActivities: [(key: Date, value: [ActivityTaskModel])] {
        groupActivitiesByDay(displayedActivities) // ✅ Use displayedActivities instead of allActivities
    }
    
    private var tasksCount: Int {
        reminders.count + routines.count + activitiesWithNoTask.count + defaultRoutines.count
    }
    
    
    // MARK: - Body
    var body: some View {
        ZStack(alignment: .top) {
            if isLoading {
                ProgressView("Loading activities...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                if selectedDay == nil {
                    if groupedActivities.isEmpty {
                        EmptyStateView(selectedDay: $selectedDay, color: settingVModel.selectedAccentColor) {}
                        
                    } else {
                        ScrollView(.vertical, showsIndicators: false) {
                            LazyVStack(alignment: .leading, spacing: 0) {
                                ForEach(groupedActivities, id: \.key) { date, activities in
                                    CalendarActivitySectionView(
                                        title: date.formatDay(),
                                        activities: activities,
                                        type: .today,
                                        date: nil,
                                        color: settingVModel.selectedAccentColor,
                                        calendarNagivationPage: .month
                                    )
                                }
                            }
                            .padding(.top)
                        }
                    }
                } else {
                    if tasksCount == 0 {
                        EmptyStateView(selectedDay: $selectedDay, color: settingVModel.selectedAccentColor) {}
                        Spacer()
                    } else {
                        ScrollView(.vertical, showsIndicators: false) {
                            LazyVStack(spacing: 0) {
                                CalendarActivitySectionView(
                                    title: "\(selectedDay?.date.formatMonthDay() ?? "Date()") Reminders",
                                    activities: reminders,
                                    type: .reminder,
                                    date: selectedDay?.date,
                                    color: settingVModel.selectedAccentColor,selectedDay: selectedDay,calendarNagivationPage: .month
                                )
                                VStack(spacing: 0) {
                                    if !routines.isEmpty {
                                        CalendarActivitySectionView(title: " \(selectedDay?.date.formatMonthDay() ?? "Date()") Routines", activities: routines, type: .routine, date: selectedDay?.date,color: settingVModel.selectedAccentColor,selectedDay: selectedDay,calendarNagivationPage: .month)
                                        
                                    }
                                    if !defaultRoutines.isEmpty {
                                        CalendarDefaultSectionView(title: "\(selectedDay?.date.formatMonthDay() ?? "Date()") Routines", activities: defaultRoutines, date: selectedDay?.date, color: settingVModel.selectedAccentColor, showTitle: routines.isEmpty, navPage: .month)
                                    }
                                }
                                CalendarActivitySectionView(
                                    title: "\(selectedDay?.date.formatMonthDay() ?? "Date()") Spontaneous Activities",
                                    activities: activitiesWithNoTask,
                                    type: .today,
                                    date: selectedDay?.date,
                                    color: settingVModel.selectedAccentColor,selectedDay: selectedDay,calendarNagivationPage: .month
                                )
                            }
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // MARK: - Data Fetching & Refresh
        .onAppear { fetchAllActivities() }
        .onChange(of: selectedDay) { _, _ in filterActivities() }
        .onChange(of: allActivities) { _, _ in handleModelChange() } // ✅ Updates when SwiftData changes
    }
    
    @MainActor
    private func fetchAllActivities() {
        Task {
            DispatchQueue.main.async { self.isLoading = true }
            
            let referenceDate = Calendar.current.date(byAdding: .month, value: monthOffset, to: Calendar.current.startOfMonth(for: Date())) ?? Date()
            
            let descriptor = FetchDescriptor<ActivityTaskModel>(
                predicate: ActivityTaskModel.allComplatedActivitiesList(referenceDate: referenceDate)
            )
            
            do {
                let fetchedActivities = try modelContext.fetch(descriptor)
                await MainActor.run {
                    self.displayedActivities = fetchedActivities
                    self.isLoading = false
                    filterActivities()
                }
            } catch {
                print("Error fetching activities: \(error)")
                await MainActor.run { self.isLoading = false }
            }
        }
    }
    
    
    // MARK: - Handle Changes in SwiftData
    private func handleModelChange() {
        DispatchQueue.main.async {
            self.isLoading = true
            fetchAllActivities() // ✅ **Reload when any activity changes**
        }
    }
    
    // MARK: - Filtering Activities
    private func filterActivities() {
        guard let selectedDate = selectedDay?.date else {
            self.reminders = []
            self.routines = []
            self.activitiesWithNoTask = []
            return
        }
        
        let calendar = Calendar.current
        let weekdayString = "\(calendar.component(.weekday, from: selectedDate))"
        
        DispatchQueue.main.async {
            withAnimation {
                self.reminders = allActivities.filter { activity in
                    calendar.isDate(activity.startDate, inSameDayAs: selectedDate) &&
                    !activity.isDeleted &&
                    activity.taskType == .reminder
                }
                let selectedDay = calendar.startOfDay(for: selectedDate)
                self.routines = allActivities.filter { activity in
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
                // ✅ Step 2: Build a set of activityText values from routines
                let routineTexts = Set(routines.map { $0.activityText })
                // ✅ Step 3: Keep only default routines whose activityText is NOT already in routines
                defaultRoutines = newDefaultRoutines.filter { defaultItem in
                    !routineTexts.contains(defaultItem.activityText)
                }
                
                self.activitiesWithNoTask = allActivities.filter { activity in
                    !activity.isDeleted && activity.regular == true &&
                    calendar.isDate(activity.startTime, inSameDayAs: selectedDate)
                }
                .sorted { ($0.complationTime ?? .distantPast) < ($1.complationTime ?? .distantPast) }
            }
            }
    }
    
    /// Groups completed activities by day using their `complationTime`.
    /// Ensures only activities completed within the target month are included.
    private func groupActivitiesByDay(_ activities: [ActivityTaskModel]) -> [(key: Date, value: [ActivityTaskModel])] {
        let calendar = Calendar.current
        // 🔹 Group by `complationTime`'s day
        let grouped = Dictionary(grouping: activities) { activity in
            calendar.startOfDay(for: activity.complationTime ?? activity.startDate)
        }
            .mapValues { group in
                group.sorted { ($0.complationTime ?? .distantPast) > ($1.complationTime ?? .distantPast) }
            }
        
        // 🔹 Sort the groups by date (descending)
        return grouped.sorted { $0.key > $1.key }
    }
    
    
}

/// 📌 **Empty State View**
fileprivate struct EmptyStateView: View {
    @Binding var selectedDay: EasyStride?
    var color: Color
    var callback: () -> Void
    var body: some View {
        Button {
            triggerVibration(for: .impactOccurred)
            selectedDay = nil
            callback()
        } label: {
            ContentUnavailableView(
                "No complated activities \(selectedDay?.date.formatMonthDay() ?? "")",
                systemImage: "tray.and.arrow.down.fill",
                description: Text("Tap here to view all activities")
            )
            .foregroundStyle(color)
        }
    }
}

// MARK: - View State Enum
enum ActivityViewState {
    case loading, loaded, empty
}
