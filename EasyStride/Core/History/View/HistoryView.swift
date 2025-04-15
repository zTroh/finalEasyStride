//
//  HistoryView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

import SwiftUI
import SwiftData
import NavigationTransitions


struct HistoryView: View {
    @State private var historyVModel = HistoryViewModel()
    @State private var path: [CalendarNagivationPage] = []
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
                    CalendarNavePageView(currentPage: .week, color: settingVModel.backgroundColor() == .dark ? Color.white : Color.black, lineStyle: settingVModel.selectedAccentColor){ selected in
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
            .navigationDestination(for: CalendarNagivationPage.self) { page in
                if page == .month {
                    VStack(spacing: AppConstants.Spacing.medium) {
                        CalendarNavePageView(currentPage: .month, color: settingVModel.backgroundColor() == .dark ? Color.white : Color.black, lineStyle: settingVModel.selectedAccentColor){ selected in
                            if selected == .week {
                                withAnimation {
                                    path.removeAll()
                                }
                            }
                        }
                        VStack(spacing: AppConstants.Spacing.small) {
                            headerView()
                            dayHeaderView()
                            InfiniteMonthlyView(
                                weekStart: $historyVModel.weekStart,
                                currentMonthOffset: $historyVModel.currentMonthOffset
                            )
                        }
                    }
                    .navigationBarBackButtonHidden(true)
                }
            }
        } .navigationTransition(.fade(.in))
        //        .animation(.easeInOut, value: historyVModel.isWeeklyView)
        //        .toolbar(.hidden)
        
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
// MARK: - InfiniteWeeklyView
struct InfiniteWeeklyView: View {
    @Binding var weekStart: WeekStart
    @Binding var selectedDay: EasyStride?
    @Query var days: [EasyStride]
    @State private var showSheet: Bool = false
    @State private var currentDaySetIndex: Int = 0
    @State private var autoScrollManager = AutoScrollManager()
    @State private var cachedDaySets: [[EasyStride]] = []
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    init(weekStart: Binding<WeekStart>, selectedDay: Binding<EasyStride?>) {
        self._weekStart = weekStart
        self._selectedDay = selectedDay
    }
    
    var body: some View {
        GeometryReader { geometry in
            VStack {
                TabView(selection: $currentDaySetIndex) {
                    ForEach(cachedDaySets.indices, id: \.self) { index in
                        WeekView(showSheet: $showSheet, selectedDay: $selectedDay, days: cachedDaySets[index], onDayTapped: autoScrollManager.pause)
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
                    .overlay(alignment: .topTrailing, content: {
                        Button {
                            selectedDay = nil
                            triggerVibration(for: .impactOccurred)
                        } label: {
                            SubHeaderIconView(iconName: AppConstants.IconNames.exitXmark, color: settingVModel.selectedAccentColor)
                        }
                        .padding()
                        
                    })
                }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            
            .onAppear {
                cachedDaySets = generateDaySets()
                autoScrollManager.start { updateDaySetIndex() }
            }
            .onDisappear {
                autoScrollManager.stop()
            }
        }
    }
    
    /// Caches weekly day sets to prevent recomputation on every render
    private func generateDaySets() -> [[EasyStride]] {
        let currentWeek = getCurrentWeekDays()
        return stride(from: 0, to: currentWeek.count, by: 3).map {
            Array(currentWeek[$0..<min($0 + 3, currentWeek.count)])
        }
    }
    
    /// Retrieves the current week’s days, ensuring only necessary date lookups occur
    private func getCurrentWeekDays() -> [EasyStride] {
        let startOfWeek = getStartOfWeek()
        let weekDays = (0..<7).compactMap { offset -> EasyStride? in
            let date = Calendar.current.date(byAdding: .day, value: offset, to: startOfWeek)!
            return days.first { $0.date.formatMonthDayYear() == date.formatMonthDayYear() } ??
            EasyStride(date: date, dayOfMonth: Calendar.current.component(.day, from: date), status: Status.none, dateMarked: date)
        }
        return weekDays
    }
    
    /// Returns the start of the current week based on user settings
    private func getStartOfWeek() -> Date {
        var calendar = Calendar.current
        calendar.firstWeekday = (weekStart == .sunday) ? 1 : 2
        return calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
    }
    
    /// Updates the `currentDaySetIndex` safely
    private func updateDaySetIndex() {
        withAnimation {
            currentDaySetIndex = (currentDaySetIndex + 1) % cachedDaySets.count
        }
    }
}



// MARK: - InfiniteMonthlyView
struct InfiniteMonthlyView: View {
    @Binding var weekStart: WeekStart
    @Binding var currentMonthOffset: Int
    @State private var monthManager = MonthManager()
    @State private var showTaskViewSheet = false
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    var body: some View {
        TabView(selection: $currentMonthOffset) {
            ForEach(monthManager.months, id: \.self) { offset in
                MonthView(monthOffset: offset, weekStart: $weekStart)
                    .onAppear {
                        monthManager.handleMonthAppearance(offset: offset)
                    }
            }
        }
        .overlay(
            CreateAllActivitiesView(displayReminder: $showTaskViewSheet, color: settingVModel.selectedAccentColor)
                .padding()
            ,
            alignment: .bottomTrailing
        )
        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
        .sheet(isPresented: $showTaskViewSheet) {
            TodayTasksView()
        }
    }
}


// MARK: - WeekView
struct WeekView: View {
    @Binding var showSheet: Bool
    @Binding var selectedDay: EasyStride?
    
    let days: [EasyStride]
    var onDayTapped: () -> Void // Callback when a day is tapped
    
    var body: some View {
        HStack(spacing: 16) {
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
        onDayTapped()
    }
}


// MARK: - MonthView
struct MonthView: View {
    let monthOffset: Int
    @Binding var weekStart: WeekStart
    @State private var selectedDay: EasyStride?
    
    // Live query that returns the saved day models (if any) for the given month.
    @Query private var days: [EasyStride]
    @State private var showSheet = true
    // MARK: - Initializer
    init(monthOffset: Int, weekStart: Binding<WeekStart>) {
        self.monthOffset = monthOffset
        self._weekStart = weekStart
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
                    MonthlyDayView(day: dayModel, selectedDay: $selectedDay)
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


fileprivate struct MonthlyActivityTextList: View {
    let currentActivities: [ActivityTaskModel]
    var modelContext: ModelContext
    
    private let textGridItem = Array(repeating: GridItem(.flexible()), count: 1)
    var body: some View {
        LazyVGrid(columns: textGridItem) {
            ForEach(currentActivities) { activity in
                ActivityCellView(activity: activity, modelContext: modelContext, showCheckbox: false)
            }
        }
        .frame(maxWidth: .infinity)
    }
}
fileprivate struct MonthlyActivityOnly: View {
    let currentActivities: [ActivityTaskModel]
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    let date: Date?
    private let textGridItem = Array(repeating: GridItem(.flexible()), count: 1)
    var body: some View {
        LazyVGrid(columns: textGridItem) {
            ForEach(currentActivities) { activity in
                TodayActivityItemView(activity: activity, currentDay: mainVModel.dayStatus, date: date)
            }
            
        }
        .frame(maxWidth: .infinity)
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
    HistoryView()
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
                                    ActivitySectionView(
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
                                ActivitySectionView(
                                    title: "Reminders",
                                    activities: reminders,
                                    type: .reminder,
                                    date: selectedDay?.date,
                                    color: settingVModel.selectedAccentColor
                                )
                                VStack(spacing: 0) {
                                    if !routines.isEmpty {
                                        ActivitySectionView(title: "Routines", activities: routines, type: .routine, date: selectedDay?.date,color: settingVModel.selectedAccentColor)
                                      
                                    }
                                    if !defaultRoutines.isEmpty {
                                        ActivitySectionViewDefault(title: "Routines", activities: defaultRoutines, date: selectedDay?.date, color: settingVModel.selectedAccentColor, showTitle: routines.isEmpty)
                                    }
                                }
                                ActivitySectionView(
                                    title: "Today Activities",
                                    activities: activitiesWithNoTask,
                                    type: .today,
                                    date: selectedDay?.date,
                                    color: settingVModel.selectedAccentColor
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
    
    // MARK: - Fetch Data Function
    @MainActor
    private func fetchAllActivities() {
        Task {
            DispatchQueue.main.async { self.isLoading = true }
            
            let descriptor = FetchDescriptor<ActivityTaskModel>(
                predicate: ActivityTaskModel.allComplatedActivitiesList(monthOffset: monthOffset)
            )
            
            do {
                let fetchedActivities = try modelContext.fetch(descriptor)
                await MainActor.run {
                    self.displayedActivities = fetchedActivities // ✅ Assign fetched activities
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
            self.reminders = displayedActivities.filter { activity in
                !activity.isDeleted && activity.taskType == .reminder &&
                calendar.isDate(activity.startDate, inSameDayAs: selectedDate)
            }
            let selectedDay = calendar.startOfDay(for: selectedDate)
            self.routines = displayedActivities.filter { activity in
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
            
            self.activitiesWithNoTask = displayedActivities.filter { activity in
                !activity.isDeleted && activity.regular == true &&
                calendar.isDate(activity.startTime, inSameDayAs: selectedDate)
            }
            .sorted { ($0.complationTime ?? .distantPast) < ($1.complationTime ?? .distantPast) }
        }
    }
    
    // MARK: - Grouping Function
    private func groupActivitiesByDay(_ activities: [ActivityTaskModel]) -> [(key: Date, value: [ActivityTaskModel])] {
        let calendar = Calendar.current
        
        // Calculate the range of the current month based on offset
        let currentMonthStart = calendar.dateInterval(of: .month, for: Date())?.start ?? Date()
        let targetMonthStart = calendar.date(byAdding: .month, value: monthOffset, to: currentMonthStart) ?? Date()
        let endOfMonth = calendar.dateInterval(of: .month, for: targetMonthStart)?.end ?? targetMonthStart
        
        // Filter completed activities for this month
        let filtered = activities.filter { item in
            !item.isDeleted &&
            item.isCompleteString == true &&
            (item.complationTime ?? Date()) >= targetMonthStart &&
            (item.complationTime ?? Date()) <= endOfMonth
        }
        
        // Group by day and sort each group by complationTime descending
        let grouped = Dictionary(grouping: filtered) { activity in
            calendar.startOfDay(for: activity.startDate)
        }.mapValues { group in
            group.sorted { ($0.complationTime ?? .distantPast) > ($1.complationTime ?? .distantPast) }
        }
        
        // Sort the groups by day descending (newest day first)
        return grouped.sorted { $0.key > $1.key }
    }
    
}

// 📌 **Reusable Section for Activity Types**
fileprivate struct ActivitySectionView: View {
    let title: String
    let activities: [ActivityTaskModel]
    let type: TaskType
    let date: Date?
    var color: Color
    var calendarNagivationPage: CalendarNagivationPage?
    @Environment(\.modelContext) private var modelContext // Inject ModelContext
    
    var body: some View {
        if activities.isEmpty { return AnyView(EmptyView()) } // Avoid unnecessary rendering
        
        return AnyView(
            HStack(alignment: .top, spacing: 15) {
                if calendarNagivationPage == .month {
                    // 📍 Vertical timeline UI (circle + line)
                    VStack( spacing: 0) {
                        SubHeaderIconView(iconName: "\(date?.formatDay() ?? title).circle", color: color)
                        RoundedRectangle(cornerRadius: 20)
                            .fill(color)
                            .frame(width: 2) // Adjusted height for better spacing
                        RoundedRectangle(cornerRadius: 22)
                            .fill(.clear)
                            .frame(width: 2, height: 25)
                    }
                }
                // 📍 Activity List Content
                VStack(alignment: .leading, spacing: 15) {
                    SubHeaderTitleView(title: date != nil ? title : "\(activities.first?.startTime.formatMonthDay() ?? "")",color: color)
                    
                    // 🔹 Uses `LazyVStack` for better performance with large lists
                    if type == .today {
                        MonthlyActivityTextList(currentActivities: activities, modelContext: modelContext)
                            .padding(.bottom)
                            .transition(.opacity)
                    } else {
                        MonthlyActivityOnly(currentActivities: activities, date: date)
                            .padding(.bottom)
                            .transition(.opacity)
                    }
                }
            }
                .animation(.easeInOut, value: activities.count) // Smooth animation when items change
        )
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
                "No complated activities \(selectedDay?.date.monthDayString() ?? "")",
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
                    ContentUnavailableView("No activities \(selectedDay?.date.monthDayString() ?? "")",
                                           systemImage: "tray.and.arrow.down.fill",
                                           description: Text("Tap to hide sheet"))
                }
                .foregroundStyle(settingVModel.selectedAccentColor)
            case .loaded:
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 10) {
                        if !reminders.isEmpty {
                            ActivitySectionView(title: "Reminders", activities: reminders, type: .reminder, date: selectedDay?.date, color: settingVModel.selectedAccentColor)
                        }
                        VStack(spacing: 0) {
                            if !routines.isEmpty {
                                ActivitySectionView(title: "Routines", activities: routines, type: .routine, date: selectedDay?.date,color: settingVModel.selectedAccentColor)
                              
                            }
                            if !defaultRoutines.isEmpty {
                                ActivitySectionViewDefault(title: "Routines", activities: defaultRoutines, date: selectedDay?.date, color: settingVModel.selectedAccentColor, showTitle: routines.isEmpty)
                            }
                        }
                        if !regularActivities.isEmpty {
                            ActivitySectionView(title: "Today activities", activities: regularActivities, type: .today, date: selectedDay?.date,color: settingVModel.selectedAccentColor)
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

// MARK: - Transition Extension
extension View {
    @ViewBuilder
    func applyTransition(for page: CalendarNagivationPage, current: CalendarNagivationPage, namespace: Namespace.ID) -> some View {
        if #available(iOS 18.0, *) {
            self
                .matchedTransitionSource(id: "world", in: namespace)
        } else {
            self
                .transition(current == page
                            ? .scale(scale: 0.95).combined(with: .opacity)
                            : .identity)
        }
    }
    @ViewBuilder
    func transitionView(for page: CalendarNagivationPage, current: CalendarNagivationPage, namespace: Namespace.ID) -> some View {
        if #available(iOS 18.0, *) {
            self
                .navigationTransition(.zoom(sourceID: "world", in: namespace))
        } else {
            self
                .transition(current == page
                            ? .scale(scale: 0.95).combined(with: .opacity)
                            : .identity)
        }
    }
}

// 📌 **Reusable Section for Activity Types**
fileprivate struct ActivitySectionViewDefault: View {
    let title: String
    let activities: [RoutineDataModel]
    let date: Date?
    var color: Color
    var calendarNagivationPage: CalendarNagivationPage?
    var showTitle: Bool = false
    @Environment(\.modelContext) private var modelContext // Inject ModelContext
    
    var body: some View {
        if activities.isEmpty { return AnyView(EmptyView()) } // Avoid unnecessary rendering
        
        return AnyView(
            HStack(alignment: .top, spacing: 15) {
                if calendarNagivationPage == .month {
                    // 📍 Vertical timeline UI (circle + line)
                    VStack( spacing: 0) {
                        SubHeaderIconView(iconName: "\(date?.formatDay() ?? title).circle", color: color)
                        RoundedRectangle(cornerRadius: 20)
                            .fill(color)
                            .frame(width: 2) // Adjusted height for better spacing
                        RoundedRectangle(cornerRadius: 22)
                            .fill(.clear)
                            .frame(width: 2, height: 25)
                    }
                }
                // 📍 Activity List Content
                VStack(alignment: .leading, spacing: 15) {
                    if showTitle {
                        SubHeaderTitleView(title: date != nil ? title : "\(activities.first?.startDate.formatMonthDay() ?? "")",color: color)
                    }

                    ForEach(activities) { activity in
                        DefaultRoutineActivityView(activity: activity)
                    }
                }
            }
                .animation(.easeInOut, value: activities.count) // Smooth animation when items change
        )
    }
}
