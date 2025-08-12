//
//  HistoryView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

import SwiftUI
import SwiftData
import CoreData
import SwiftUINavigationTransitions

struct CalendarMainView: View {
    
    // MARK: - Environment Objects
    @Environment(HistoryViewModel.self) private var historyVModel: HistoryViewModel
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(\.modelContext) private var modelContext: ModelContext    // MARK: - Caching
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    
    // MARK: - State
    @State private var path: [CalendarNavigationPage] = []
    @State private var showTaskViewSheet = false
    @State private var monthManager = MonthManager()
    
    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                CalendarWeeklyMainView(mainVModel: mainVModel, settingVModel: settingVModel, historyVModel: historyVModel, path: $path, colorScheme: colorScheme, modelContext: modelContext)
            }
            .navigationDestination(for: CalendarNavigationPage.self) { page in
                if page == .month {
                    CalendarMainMonthView(mainVModel: mainVModel, settingVModel: settingVModel, historyVModel: historyVModel, path: $path, colorScheme: colorScheme)
                        .environment(monthManager)
                }
            }
        }
        .navigationTransition(.slide)
    }
    
}

// MARK: - RoutineCacheItem
private struct ActivityCacheItem {
    let activities: [ActivityTaskModel]
    let timestamp: Date
}


// MARK: - InfiniteMonthlyView
struct InfiniteMonthlyView: View {
    // MARK: - Environment Objects
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(MonthManager.self) private var monthManager: MonthManager
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    @Environment(\.modelContext) private var modelContext: ModelContext    // MARK: - Caching
    
    // MARK: - Bindings
    @Binding var showTaskViewSheet: Bool
    
    // MARK: - State
    @State var historyVModel: HistoryViewModel
    @State private var routines: [RoutineDataModel] = []
    @State private var activitiesCache: [Int: ActivityCacheItem] = [:] // [MonthOffset: RoutineCacheItem]
    @State private var isFetching = false
    @State private var selectedOffset: Int? = nil
    
    // MARK: - Properties
    private let maxCacheSize = 10
    
    var body: some View {
        VStack {
            dayHeaderView()
            TabView(selection: $historyVModel.currentMonthOffset) {
                ForEach(monthManager.months, id: \.self) { offset in
                    MonthView(monthOffset: offset, weekStart: historyVModel.weekStart, routines: routines, activities: avtivitiesForMonth(offset: offset))
                        .onAppear {
                            prefetchActivitiesIfNeeded(for: offset)
                        }
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            .onChange(of: historyVModel.currentMonthOffset) { _, newValue in
                monthManager.handleMonthAppearance(offset: newValue)
                prefetchActivitiesIfNeeded(for: newValue)
            }
            .overlay(
                CreateAllActivitiesView(displayReminder: $showTaskViewSheet, settingVModel: settingVModel, color: settingVModel.selectedAccentColor)
                    .padding()
                ,
                alignment: .bottomTrailing
            )
            .sheet(isPresented: $showTaskViewSheet) {
                
            } content: {
                TodayTasksView( mainVModel: mainVModel, settingVModel: settingVModel, historyVModel: historyVModel, colorScheme: colorScheme, modelContext: modelContext)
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
                    baseFontSize: 20,
                    sizeMultiplier: 1.0,
                    maxFontSize: 24
                )
                .frame(maxWidth: .infinity, maxHeight: 20)
                .foregroundColor(historyVModel.isWeekendDay(index: index) ? .red : settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black)
            }
        }
        .padding([.horizontal])
    }
    
    private func prefetchActivitiesIfNeeded(for offset: Int) {
        // ✅ Skip if cache is fresh
        if let cached = activitiesCache[offset], !Self.isCacheStale(cached.timestamp) {
            return
        }
        
        // ✅ Prevent overlapping fetches
        guard !isFetching else { return }
        isFetching = true
        
        Task(priority: .background) {
            let calendar = Calendar.current
            guard let startOfMonth = calendar.date(byAdding: .month, value: offset, to: Date()) else {
                await MainActor.run { self.isFetching = false }
                return
            }
            
            let start = calendar.date(from: calendar.dateComponents([.year, .month], from: startOfMonth)) ?? Date()
            let end = calendar.date(byAdding: .month, value: 1, to: start) ?? Date()
            
            // Define SwiftData descriptors
            let activityDescriptor = FetchDescriptor<ActivityTaskModel>(
                predicate: #Predicate { $0.startDate >= start && $0.startDate < end && $0.isDeletedString == "notDeleted"},
                sortBy: [SortDescriptor(\.startDate)]
            )
            
            let routinesDescriptor = FetchDescriptor<RoutineDataModel>(
                predicate: #Predicate { $0.isDeletedString == "notDeleted" },
                sortBy: [SortDescriptor(\.startDate)]
            )
            
            do {
                // ✅ Perform SwiftData fetch on background thread
                let fetchedActivities = try self.modelContext.fetch(activityDescriptor)
                let fetchedRoutines = try self.modelContext.fetch(routinesDescriptor)
                
                let item = ActivityCacheItem(activities: fetchedActivities, timestamp: Date())
                
                // ✅ Safely update UI state from main thread only if data changed
                await MainActor.run {
                    if self.routines != fetchedRoutines {
                        self.routines = fetchedRoutines
                    }
                    if let cached = self.activitiesCache[offset] {
                        if cached.activities != item.activities {
                            if self.activitiesCache.count >= self.maxCacheSize {
                                Self.removeOldestCacheEntry(from: &self.activitiesCache)
                            }
                            self.activitiesCache[offset] = item
                        }
                    } else {
                        if self.activitiesCache.count >= self.maxCacheSize {
                            Self.removeOldestCacheEntry(from: &self.activitiesCache)
                        }
                        self.activitiesCache[offset] = item
                    }
                    self.isFetching = false
                }
            } catch {
                await MainActor.run {
                    print("❌ Failed to fetch activities: \(error.localizedDescription)")
                    self.isFetching = false
                }
            }
        }
    }
    
    
    private static func isCacheStale(_ timestamp: Date) -> Bool {
        Date().timeIntervalSince(timestamp) > 60 * 60 * 24 // older than 1 day
    }
    
    private static func removeOldestCacheEntry(from cache: inout [Int: ActivityCacheItem]) {
        if let oldestKey = cache.min(by: { $0.value.timestamp < $1.value.timestamp })?.key {
            cache.removeValue(forKey: oldestKey)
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
    @State private var computedDaysInMonth: [EasyStride] = [] // ✅ Computed month days
    @State private var showSheet = true
    
    @Query private var days: [EasyStride] // ✅ Live query for saved EasyStride
    
    // MARK: - Initializer
    init(monthOffset: Int, weekStart: WeekStart, routines: [RoutineDataModel], activities: [ActivityTaskModel]) {
        self.monthOffset = monthOffset
        self.weekStart = weekStart
        self.routines = routines
        self.activities = activities
        self._days = Query(filter: EasyStride.filterList(monthOffset: monthOffset))
    }
    
    // MARK: - Static Helpers
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()
    
    // MARK: - Body
    var body: some View {
        VStack {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7)) {
                ForEach(computedDaysInMonth, id: \.id) { dayModel in
                    ReusableDayView(day: dayModel, selectedDay: $selectedDay, activities: activities, routines: routines,useCircleIndicator: true,
                                    allowDeselectOnTap: true)
                }
            }
            .padding(.horizontal)
            .frame(maxWidth: .infinity, alignment: .top)
            Spacer()
        }
        .onAppear(perform: computeDaysInBackground)
        .customBottomSheet(
            isPresented: $showSheet,
            title:selectedDay != nil ? "\(selectedDay?.date.formatMonthDay() ?? "") activities" : "Complated activities"
        ) {
            MonthViewActivitySheet(monthOffset: monthOffset, selectedDay: $selectedDay)
        }
    }
    
    // MARK: - Compute Days in Background
    /// Builds the full set of EasyStride days and placeholders asynchronously
    private func computeDaysInBackground() {
        Task(priority: .background) {
            let calendar = Calendar.current
            guard let startOfMonth = calendar.date(byAdding: .month, value: monthOffset, to: startOfCurrentMonth()),
                  let firstDayOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: startOfMonth)),
                  let range = calendar.range(of: .day, in: .month, for: startOfMonth) else {
                return
            }
            
            let formatter = MonthView.dateFormatter
            
            let savedDaysDict = Dictionary(uniqueKeysWithValues: days.compactMap { day in
                let key = formatter.string(from: day.date)
                return (key, day)
            })
            
            var monthDays: [EasyStride] = []
            
            let startOfWeekday = startOfWeekDayForMonth(from: firstDayOfMonth)
            for _ in 0..<startOfWeekday {
                monthDays.append(EasyStride(date: Date(), dayOfMonth: nil, status: nil, dateMarked: nil))
            }
            
            for day in range {
                guard let date = calendar.date(byAdding: .day, value: day - 1, to: firstDayOfMonth) else { continue }
                let key = formatter.string(from: date)
                if let saved = savedDaysDict[key] {
                    monthDays.append(saved)
                } else {
                    monthDays.append(EasyStride(date: date, dayOfMonth: day, status: Status.none, dateMarked: date))
                }
            }
            
            await MainActor.run {
                self.computedDaysInMonth = monthDays
            }
        }
    }
    
    // MARK: - Date Utilities
    func startOfCurrentMonth() -> Date {
        Calendar.current.dateInterval(of: .month, for: Date())?.start ?? Date()
    }
    
    func startOfWeekDayForMonth(from firstDayOfMonth: Date) -> Int {
        var weekday = Calendar.current.component(.weekday, from: firstDayOfMonth) - 1
        if weekStart == .monday {
            weekday = weekday == 0 ? 6 : weekday - 1
        }
        return weekday
    }
}

//fileprivate struct HomeIcon: View {
//    @Environment(\.dismiss) var dismiss
//    var body: some View {
//        Button {
//            dismiss()
//        } label: {
//            HeaderIconView(iconName: AppConstants.IconNames.home)
//        }
//        
//        ScalableImageView(imageName: AppConstants.IconNames.history, baseSize: 43, sizeMultiplier: 0.8, maxSize: 43)
//            .foregroundColor(Color.white)
//    }
//}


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
    @Query(filter: CategoryModel.returnAllCategories()) private var categories: [CategoryModel] // Fetches all categories
    
    @State private var allMianRoutines: [RoutineDataModel] = []
    @State private var displayedActivities: [ActivityTaskModel] = []
    @State private var allActivities: [ActivityTaskModel] = [] // ✅ Keep this
    @State private var reminders: [ActivityTaskModel] = []
    @State private var routines: [ActivityTaskModel] = []
    @State private var activitiesWithNoTask: [ActivityTaskModel] = []
    @State private var defaultRoutines: [RoutineDataModel] = []
    @State private var isLoading: Bool = true
    @State private var debounceWorkItem: DispatchWorkItem?         // Debounces rapid SwiftData changes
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
                if selectedDay == nil  {
                    if groupedActivities.isEmpty {
                        EmptyStateView(selectedDay: $selectedDay, enableVibration: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor) {}
                        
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
                        EmptyStateView(selectedDay: $selectedDay, enableVibration: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor) {}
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
                                        CalendarDefaultSectionView(title: "\(selectedDay?.date.formatMonthDay() ?? "Date()") Routines", activities: defaultRoutines, date: selectedDay?.date, color: settingVModel.selectedAccentColor, showTitle: routines.isEmpty)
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
                            .padding(.top, AppConstants.Spacing.small)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // MARK: - Data Fetching & Refresh
        // ✅ SwiftData listener: Refresh when activities change
        .onReceive(NotificationCenter.default.publisher(for: .NSManagedObjectContextObjectsDidChange)) { notification in
            handleSwiftDataChanges(notification: notification)
        }
        .onAppear { fetchAllActivities() }
        .onChange(of: selectedDay) { _, _ in filterActivities() }
        .onChange(of: allActivities) { _, _ in handleModelChange() } // ✅ Updates when SwiftData changes
    }
    private func fetchAllActivities() {
        Task(priority: .background) {
            await MainActor.run { self.isLoading = true }
            
            let referenceDate = Calendar.current.date(byAdding: .month, value: monthOffset, to: Calendar.current.startOfMonth(for: Date())) ?? Date()
            
            let descriptor = FetchDescriptor<ActivityTaskModel>(
                predicate: ActivityTaskModel.allComplatedActivitiesList(referenceDate: referenceDate)
            )
            
            let allActivitiesDescriptor = FetchDescriptor<ActivityTaskModel>(
                predicate: #Predicate { $0.isDeletedString == "notDeleted" },
                sortBy: [SortDescriptor(\.complationTime, order: .reverse)]
            )
            let allRoutinesDescriptor = FetchDescriptor<RoutineDataModel> (
                predicate: RoutineDataModel.returnAllRoutines()
            )
            
            do {
                let fetchedComplatedAcitvities = try modelContext.fetch(descriptor)
                
                let fetchedAllActivities = try modelContext.fetch(allActivitiesDescriptor)
                let fetchedAllRoutines = try modelContext.fetch(allRoutinesDescriptor)
                
                await MainActor.run {
                    self.displayedActivities = fetchedComplatedAcitvities
                    self.allActivities = fetchedAllActivities
                    self.allMianRoutines = fetchedAllRoutines
                    self.isLoading = false
                    filterActivities()
                }
            } catch {
                print("Error fetching activities: \(error)")
                await MainActor.run { self.isLoading = false }
            }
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
                fetchAllActivities()
            }
            
            debounceWorkItem = workItem
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3, execute: workItem)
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
        
        self.reminders = allActivities.filter { activity in
            calendar.isDate(activity.startDate, inSameDayAs: selectedDate) &&
            activity.taskType == .reminder
        }
        
        let selectedDay = calendar.startOfDay(for: selectedDate)
        self.routines = allActivities.filter { activity in
            guard activity.taskType == .routine
            else { return false }
            
            // ✅ Only match routines that *start* on the selected day (ignores weekday match)
            let routineStartDay = calendar.startOfDay(for: activity.startDate)
            return selectedDay == routineStartDay
        }
        let newDefaultRoutines = allMianRoutines.filter { activity in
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
            activity.regular == true &&
            calendar.isDate(activity.startTime, inSameDayAs: selectedDate)
        }
        .sorted { ($0.complationTime ?? .distantPast) < ($1.complationTime ?? .distantPast) }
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
    var enableVibration: Bool = true
    var color: Color
    var callback: () -> Void
    var body: some View {
        ContentUnavailableView(
            "No complated activities \(selectedDay?.date.formatMonthDay() ?? "")",
            systemImage: "tray.and.arrow.down.fill",
            description: Text("Tap here to view all activities")
        )
        .foregroundStyle(color)
        .onTapGesture {
            if enableVibration {
                triggerVibration(for: .impactOccurred)
            }
            selectedDay = nil
            callback()
        }
    }
}

// MARK: - View State Enum

