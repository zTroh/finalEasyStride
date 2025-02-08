//
//  HistoryView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

import SwiftUI
import SwiftData

struct HistoryView: View {
    @State private var historyVModel = HistoryViewModel()
    @State private var navPage: CalendarNagivationPage = .week
    @State private var showTaskViewSheet = false
    var body: some View {
        ZStack {
            //            BackgroundColor()
            VStack {
                CalendarNavePageView(navPage: $navPage)
                if navPage == .week {
                    InfiniteWeeklyView(weekStart: $historyVModel.weekStart, selectedDay: $historyVModel.selectedDay)
                        .transition(.scale(scale: 0.1, anchor: .center).combined(with: .opacity))
                } else {
                    VStack {
                        HStack {
                            HeaderTitleView(title: historyVModel.headerTitle(navPage: navPage), bold: true)
                            Spacer()
                            if historyVModel.currentMonthOffset != 0 {
                                Button {
                                    withAnimation {
                                        historyVModel.currentMonthOffset = 0
                                        historyVModel.currentWeekOffset = 0
                                    }
                                } label: {
                                    if historyVModel.currentMonthOffset < 0 {
                                        HStack(spacing: AppConstants.Spacing.small) {
                                            MidStringView(title: "Back")
                                            HeaderIconView(iconName: "arrow.uturn.right.circle.fill", color: .black)
                                                .clipShape(Circle())
                                        }
                                        .padding(.leading)
                                    } else {
                                        HStack(spacing: AppConstants.Spacing.small) {
                                            HeaderIconView(iconName: "arrow.uturn.backward.circle.fill", color: .black)
                                                .clipShape(Circle())
                                            MidStringView(title: "Back")
                                        }
                                        .padding(.trailing)
                                    }
                                }
                                .padding(5)
                                .background(.green)
                                .clipShape(Capsule())
                                .transition(.move(edge: .trailing).combined(with: .opacity))
                                .animation(.easeInOut, value: historyVModel.currentMonthOffset)
                            }
                            
                            
                            
                        }
                        .padding(.horizontal)
                        HStack(spacing: 8) {
                            ForEach(0..<7, id: \.self) { index in
                                ScalableTextView(bold: false, text: dayName(index: index), baseFontSize: 16, sizeMultiplier: 1.0, maxFontSize: 20)
                                    .frame(maxWidth: .infinity, maxHeight: 20)
                                    .foregroundColor(isWeekendDay(index: index) ? .red : .black)
                            }
                        }
                        .padding([.horizontal, .bottom])
                        InfiniteMonthlyView(weekStart: $historyVModel.weekStart, currentMonthOffset: $historyVModel.currentMonthOffset)
                    }
                    .transition(.scale(scale: 1, anchor: .center).combined(with: .opacity))
                }
                
            }
            
        }
        .overlay(
            CreateAllActivitiesView(displayReminder: $showTaskViewSheet)
                .padding(),
            alignment: .bottomTrailing
            
        )
        .animation(.easeInOut, value: historyVModel.isWeeklyView)
        .toolbar(.hidden)
        .sheet(isPresented: $showTaskViewSheet) {
            TodayTasksView(passingEditActivity: nil)
        }
    }
    func isWeekendDay(index: Int) -> Bool {
        if historyVModel.weekStart == .sunday {
            return index == 0 || index == 6
        } else {
            return index == 5 || index == 6
        }
    }
    func dayName(index: Int) -> String {
        let formatter = DateFormatter()
        var weekdaySymbols = formatter.shortStandaloneWeekdaySymbols!
        
        if historyVModel.weekStart == .monday {
            let sunday = weekdaySymbols.removeFirst()
            weekdaySymbols.append(sunday)
        }
        
        return weekdaySymbols[index]
    }
    
}
// MARK: - InfiniteWeeklyView

struct InfiniteWeeklyView: View {
    @Binding var weekStart: WeekStart
    @Binding var selectedDay: EasyStride?
    @Query var days: [EasyStride]
    @State private var currentDaySetIndex: Int = 0
    @State private var timer: Timer? = nil
    @State private var isPaused: Bool = false // Track if the auto-scrolling is paused
    
    init(weekStart: Binding<WeekStart>, selectedDay: Binding<EasyStride?>) {
        self._weekStart = weekStart
        self._selectedDay = selectedDay
    }
    
    var body: some View {
        GeometryReader { geometry in
            
            VStack {
                // Dynamic TabView, centered initially, moves to top when ScrollView appears
                TabView(selection: $currentDaySetIndex) {
                    ForEach(0..<daySets().count, id: \.self) { index in
                        WeekView(selectedDay: $selectedDay, days: daySets()[index], onDayTapped: pauseAutoScroll)
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .frame(height: geometry.size.height * 0.26) // Dynamic height for the TabView (20% of the screen)
                .offset(y: selectedDay == nil  ? (geometry.size.height / 2 - geometry.size.height * 0.2) : 0) // Center it first, move it to top
                .animation(.easeInOut, value: selectedDay) // Smooth animation to move the TabView
                if selectedDay != nil {
                    WeeklyViewActivitySheet(selectedDay: $selectedDay){
                        runAutoScrolling()
                    }
                }
            }
            .frame(maxHeight: .infinity, alignment: .top) // Push everything to the top
            .onAppear {
                startAutoScroll() // Start auto-scrolling when the view appears
            }
            .onDisappear {
                stopAutoScroll() // Stop auto-scrolling when the view disappears
            }
        }
    }
    
    // Split the week into sets of 3 days
    func daySets() -> [[EasyStride]] {
        let currentWeek = getCurrentWeekDays()
        var dayChunks: [[EasyStride]] = []
        var chunk: [EasyStride] = []
        
        for (index, day) in currentWeek.enumerated() {
            chunk.append(day)
            if chunk.count == 3 || index == currentWeek.count - 1 {
                dayChunks.append(chunk)
                chunk = []
            }
        }
        return dayChunks
    }
    
    // Get the days for the current week
    func getCurrentWeekDays() -> [EasyStride] {
        let startOfWeek = getStartOfWeek()
        return (0..<7).map { offset in
            let date = Calendar.current.date(byAdding: .day, value: offset, to: startOfWeek)!
            if let savedDay = days.first(where: { $0.date.formatMonthDayYear() == date.formatMonthDayYear()}) {
                return savedDay
            }
            return EasyStride(date: date, dayOfMonth: Calendar.current.component(.day, from: date), status: Status.none, dateMarked: date)
        }
    }
    
    // Get the start of the current week
    func getStartOfWeek() -> Date {
        let calendar = Calendar.current
        if weekStart == .sunday {
            return calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        } else {
            var modifiedCalendar = calendar
            modifiedCalendar.firstWeekday = 2
            return modifiedCalendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        }
    }
    
    // Automatically scroll through the day sets
    func startAutoScroll() {
        timer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
            withAnimation {
                if currentDaySetIndex < daySets().count - 1 {
                    currentDaySetIndex += 1
                } else {
                    currentDaySetIndex = 0 // Reset to the first set after the last one
                }
            }
        }
        isPaused = false // Reset pause state when auto-scrolling starts
    }
    
    // Stop the auto-scrolling timer
    func stopAutoScroll() {
        timer?.invalidate()
        timer = nil
    }
    
    // Pause auto-scrolling when a day is tapped
    func pauseAutoScroll() {
        stopAutoScroll()
        isPaused = true
    }
    
    func runAutoScrolling() {
        if isPaused {
            resumeAutoScroll()
        } else {
            pauseAutoScroll()
        }
    }
    
    // Resume auto-scrolling when the button is tapped
    func resumeAutoScroll() {
        startAutoScroll()
    }
}

// MARK: - InfiniteMonthlyView
struct InfiniteMonthlyView: View {
    @Binding var weekStart: WeekStart
    @Binding var currentMonthOffset: Int
    @State private var months: [Int] = Array(-5...5) // Optimized smaller range of months
    var body: some View {
        TabView(selection: $currentMonthOffset) {
            ForEach(months, id: \.self) { offset in
                MonthView(monthOffset: offset, weekStart: $weekStart)
                    .onAppear {
                        // Append more months dynamically when reaching the last month
                        if offset == months.last {
                            addMoreMonths(at: .end)
                        }
                        // Prepend months if reaching the first month
                        if offset == months.first {
                            addMoreMonths(at: .start)
                        }
                    }
            }
        }
        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
    }
    
    enum ScrollPosition {
        case start
        case end
    }
    
    private func addMoreMonths(at position: ScrollPosition) {
        let batchSize = 5 // Smaller batch size to reduce memory usage
        switch position {
        case .start:
            let firstMonth = months.first ?? 0
            months.insert(contentsOf: Array(firstMonth - batchSize..<firstMonth), at: 0)
        case .end:
            let lastMonth = months.last ?? 0
            months.append(contentsOf: Array(lastMonth + 1...lastMonth + batchSize))
        }
    }
}

// MARK: - WeekView
struct WeekView: View {
    @Binding var selectedDay: EasyStride?
    let days: [EasyStride]
    var onDayTapped: () -> Void // Callback when a day is tapped
    
    var body: some View {
        HStack(spacing: 16) {
            ForEach(days, id: \.self) { dayModel in
                WeekDayView(day: dayModel) {
                    withAnimation {
                        selectedDay = dayModel
                        onDayTapped()
                    }
                }
            }
        }
    }
}

// MARK: - MonthView
struct MonthView: View {
    let monthOffset: Int
    @Binding var weekStart: WeekStart
    @State private var selectedDay: EasyStride?
    
    // Live query that returns the saved day models (if any) for the given month.
    @Query private var days: [EasyStride]
    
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
        VStack {
            // Display the month grid with 7 columns (one for each day of the week).
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7)) {
                ForEach(daysInMonth, id: \.self) { dayModel in
                    MonthlyDayView(day: dayModel, selectedDay: $selectedDay)
                }
            }
            .padding(.horizontal)
            
            // Display a sheet with activities for the selected day.
            MonthViewActivitySheet(monthOffset: monthOffset, selectedDay: $selectedDay)
        }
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
                ActivityCellView(activity: activity, modelContext: modelContext)
            }
        }
        .frame(maxWidth: .infinity)
    }
}
fileprivate struct MonthlyActivityOnly: View {
    let currentActivities: [ActivityTaskModel]
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    
    private let textGridItem = Array(repeating: GridItem(.flexible()), count: 1)
    var body: some View {
        LazyVGrid(columns: textGridItem) {
            ForEach(currentActivities) { activity in
                TodayActivityItemView(activity: activity, currentDay: mainVModel.dayStatus)
            }
            
        }
        .frame(maxWidth: .infinity)
    }
}

//fileprivate struct BackToCurrentMonthButton:View {
//    @Bindable var hVModel: HistoryViewModel
//    var body: some View {
//        Button{
//            withAnimation {
//                hVModel.currentMonthOffset = 0
//                hVModel.currentWeekOffset = 0
//            }
//        }label: {
//            HeaderIconView(iconName: AppConstants.IconNames.currentMonth)
//        }
//    }
//}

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
/// Displays a monthly view of activities by grouping and filtering a single live query.
/// Uses in‐memory filtering and caching to reduce database calls.
fileprivate struct MonthViewActivitySheet: View {
    // MARK: Environment & Dependencies
    @Environment(\.modelContext) private var modelContext
    
    // MARK: Input Parameters
    let monthOffset: Int
    @Binding var selectedDay: EasyStride?
    
    // MARK: Live Query
    /// Single live query that fetches all completed activities for the given month.
    @Query private var allActivities: [ActivityTaskModel]
    
    // MARK: Local State & Cache
    @State private var cachedActivities: [ActivityTaskModel] = []
    @State private var reminders: [ActivityTaskModel] = []
    @State private var routines: [ActivityTaskModel] = []
    @State private var activitiesWithNoTask: [ActivityTaskModel] = []
    @State private var isLoading: Bool = true
    
    /// A static cache keyed by month (formatted as "yyyy-MM")
    private static var activityCache: [String: [ActivityTaskModel]] = [:]
    
    // MARK: Computed Properties
    /// Groups only completed activities (isCompleteString == true) by day.
    private var groupedActivities: [(key: Date, value: [ActivityTaskModel])] {
        groupActivitiesByDay(cachedActivities)
    }
    
    /// Total number of activities (reminders + routines + regular) for the selected day.
    private var tasksCount: Int {
        reminders.count + routines.count + activitiesWithNoTask.count
    }
    
    // MARK: - Body
    var body: some View {
        ZStack {
            if isLoading {
                ProgressView("Loading activities...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                if selectedDay == nil {
                    // When no day is selected, show grouped completed activities for the month.
                    if groupedActivities.isEmpty {
                        EmptyStateView(selectedDay: $selectedDay)
                    } else {
                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(alignment: .leading, spacing: 0) {
                                ForEach(groupedActivities, id: \.key) { date, activities in
                                    ActivitySectionView(
                                        title: date.formatDay(),
                                        activities: activities,
                                        type: .today,
                                        date: nil
                                    )
                                }
                            }
                            .padding(.top)
                        }
                    }
                } else {
                    // When a day is selected, show its filtered activities.
                    if tasksCount == 0 {
                        EmptyStateView(selectedDay: $selectedDay)
                    } else {
                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(spacing: 0) {
                                ActivitySectionView(
                                    title: "Completed Activities",
                                    activities: activitiesWithNoTask,
                                    type: .today,
                                    date: selectedDay?.date
                                )
                                
                                ActivitySectionView(
                                    title: "Routines",
                                    activities: routines,
                                    type: .routine,
                                    date: selectedDay?.date
                                )
                                
                                ActivitySectionView(
                                    title: "Reminders",
                                    activities: reminders,
                                    type: .reminder,
                                    date: selectedDay?.date
                                )
                            }
                            .padding(.top)
                        }
                    }
                }
            }
        }
        .padding(.horizontal)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black)
        .cornerRadius(25, corners: [.topLeft, .topRight])
        // MARK: - Data Fetching & Refresh
        .onAppear {
            fetchAllActivities()
        }
        .onChange(of: selectedDay) {
            filterActivities()
        }
        .onChange(of: allActivities) {
            handleModelChange() // Detects new activity additions automatically
        }
    }
    
    // MARK: - Data Fetching Functions
    
    /// Fetches all activities from the database for the given month.
    private func fetchAllActivities() {
        Task {
            let monthDate = getStartOfMonth(monthOffset: monthOffset)
            let key = cacheKey(for: monthDate)
            
            // Use cache if available
            if let cachedData = Self.activityCache[key] {
                DispatchQueue.main.async {
                    self.cachedActivities = cachedData
                    self.isLoading = false
                    filterActivities()
                }
                return
            }
            
            DispatchQueue.main.async { self.isLoading = true }
            
            // Use a FetchDescriptor with your predicate for the month
            let descriptor = FetchDescriptor<ActivityTaskModel>(
                predicate: ActivityTaskModel.allComplatedActivitiesList(monthOffset: monthOffset)
            )
            
            do {
                let fetched = try modelContext.fetch(descriptor)
                DispatchQueue.main.async {
                    self.cachedActivities = fetched
                    Self.activityCache[key] = fetched // Update cache
                    self.isLoading = false
                    filterActivities()
                }
            } catch {
                print("Error fetching activities: \(error)")
                DispatchQueue.main.async {
                    self.isLoading = false
                }
            }
        }
    }
    
    /// Refreshes the activities (for example, when model data changes).
    private func handleModelChange() {
        DispatchQueue.main.async {
            self.isLoading = true
            Self.activityCache.removeAll() // Clear cache
            fetchAllActivities()
        }
    }
    
    // MARK: - In-Memory Filtering
    
    /// Filters the cached activities based on the selected day.
    private func filterActivities() {
        guard let selectedDate = selectedDay?.date else {
            self.reminders = []
            self.routines = []
            self.activitiesWithNoTask = []
            return
        }
        let calendar = Calendar.current
        let weekdayString = "\(calendar.component(.weekday, from: selectedDate))"
        
        self.reminders = cachedActivities.filter { activity in
            !activity.isDeleted &&
            activity.taskType == .reminder &&
            calendar.isDate(activity.startTime, inSameDayAs: selectedDate)
        }
        
        self.routines = cachedActivities.filter { activity in
            !activity.isDeleted &&
            activity.taskType == .routine &&
            (activity.daysOfWeek?.contains(weekdayString) == true)
        }
        
        self.activitiesWithNoTask = cachedActivities.filter { activity in
            activity.regular == true &&
            calendar.isDate(activity.startTime, inSameDayAs: selectedDate)
        }
    }
    
    // MARK: - Grouping Function
    
    /// Groups completed activities (isCompleteString == true) by day.
    private func groupActivitiesByDay(_ activities: [ActivityTaskModel]) -> [(key: Date, value: [ActivityTaskModel])] {
        let calendar = Calendar.current
        let grouped = Dictionary(
            grouping: activities.filter { $0.isCompleteString == true }
        ) { calendar.startOfDay(for: $0.startTime) }
        return grouped.sorted { $0.key > $1.key }
    }
    
    // MARK: - Utility Functions
    
    /// Returns the start of the month for a given offset.
    private func getStartOfMonth(monthOffset: Int) -> Date {
        let calendar = Calendar.current
        let currentMonthStart = calendar.dateInterval(of: .month, for: Date())?.start ?? Date()
        return calendar.date(byAdding: .month, value: monthOffset, to: currentMonthStart) ?? Date()
    }
    
    /// Returns a cache key string based on a date (formatted as "yyyy-MM").
    private func cacheKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"
        return formatter.string(from: date)
    }
}



// 📌 **Reusable Section for Activity Types**
fileprivate struct ActivitySectionView: View {
    let title: String
    let activities: [ActivityTaskModel]
    let type: TaskType
    let date: Date?
    
    @Environment(\.modelContext) private var modelContext // Inject ModelContext
    
    var body: some View {
        if activities.isEmpty { return AnyView(EmptyView()) } // Avoid unnecessary rendering
        
        return AnyView(
            HStack(alignment: .top, spacing: 15) {
                
                // 📍 Vertical timeline UI (circle + line)
                VStack(spacing: 0) {
                    SubHeaderIconView(iconName: "\(date?.formatDay() ?? title).circle")
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white)
                        .frame(width: 2) // Adjusted height for better spacing
                }
                
                // 📍 Activity List Content
                VStack(alignment: .leading, spacing: 15) {
                    SubHeaderTitleView(title: date != nil ? title : "")
                    
                    // 🔹 Uses `LazyVStack` for better performance with large lists
                    if type == .today {
                        MonthlyActivityTextList(currentActivities: activities, modelContext: modelContext)
                            .padding(.bottom)
                            .transition(.opacity)
                    } else {
                        MonthlyActivityOnly(currentActivities: activities)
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

    var body: some View {
        Spacer()
        Button {
            selectedDay = nil
        } label: {
            ContentUnavailableView(
                "No complated activities \(selectedDay?.date.monthDayString() ?? "")",
                systemImage: "tray.and.arrow.down.fill",
                description: Text("Tap here to view all activities")
            )
            .foregroundStyle(.red)
        }
    }
}


fileprivate struct WeeklyViewActivitySheet:  View  {
    @Environment(\.modelContext) private var modelContext
    @Query private var  reminder: [ActivityTaskModel]
    @Query private var  routines: [ActivityTaskModel]
    @Query private var  activitiesWithNoTask: [ActivityTaskModel]
    @Binding var selectedDay: EasyStride?
    
    var tasksCount: Int {
        reminder.count + routines.count + activitiesWithNoTask.count
    }
    var onDayTapped: () -> Void
    init( selectedDay:Binding <EasyStride?>, onDayTapped: @escaping () -> Void) {
        self._reminder = Query(filter: ActivityTaskModel.returnReminders(date: selectedDay.wrappedValue?.date ?? Date()))
        self._activitiesWithNoTask = Query(filter: ActivityTaskModel.regular(date: selectedDay.wrappedValue?.date ?? Date()))
        self._routines = Query(filter: ActivityTaskModel.returnRoutines(date: selectedDay.wrappedValue?.date ?? Date()))
        self._selectedDay = selectedDay
        self.onDayTapped = onDayTapped
    }
    
    var body: some View {
        ZStack {
            if ( tasksCount == 0){
                Spacer()
                Button{
                    selectedDay = nil
                    onDayTapped()
                } label: {
                    ContentUnavailableView(" No activities \(selectedDay?.date.monthDayString() ?? "")", systemImage: "tray.and.arrow.down.fill", description: Text("Tap hide sheet"))
                }
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 25) {
                        if selectedDay != nil {
                            VStack(spacing: AppConstants.Spacing.small) {
                                if activitiesWithNoTask.isEmpty == false {
                                    VStack(spacing: 15) {
                                        SubHeaderTitleView(title:"Activites for \(selectedDay!.date.monthDayString())")
                                            .padding()
                                            .frame(maxWidth: .infinity)
                                            .background(.green)
                                            .shadow(color: .black.opacity(0.2), radius: 8, x: 5, y: 5)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 0)
                                                    .stroke(Color.clear, lineWidth: 4)
                                                    .shadow(color: .red.opacity(0.8), radius: 10, x: -5, y: -5)
                                                    .clipShape(RoundedRectangle(cornerRadius: 0))
                                                    .blendMode(.overlay))
                                        MonthlyActivityTextList(currentActivities: activitiesWithNoTask, modelContext: modelContext)
                                            .padding(.horizontal)
                                    }
                                }
                                if routines.isEmpty == false {
                                    VStack(spacing: 15) {
                                        SubHeaderTitleView(title:"Routines for \(selectedDay!.date.monthDayString())")
                                            .padding()
                                            .frame(maxWidth: .infinity)
                                            .background(.green)
                                            .shadow(color: .black.opacity(0.2), radius: 8, x: 5, y: 5)
                                            .overlay(
                                                // Inner shadow effect
                                                RoundedRectangle(cornerRadius: 0)
                                                    .stroke(Color.clear, lineWidth: 4)
                                                    .shadow(color: .white.opacity(0.8), radius: 10, x: -5, y: -5)
                                                    .clipShape(RoundedRectangle(cornerRadius: 0))
                                                    .blendMode(.overlay) // Overlay blend mode helps with the shadow effect
                                            )
                                        MonthlyActivityOnly(currentActivities: routines)
                                            .padding(.horizontal)
                                    }
                                }
                                if reminder.isEmpty == false {
                                    
                                    
                                    VStack(spacing: 15) {
                                        SubHeaderTitleView(title:"Reminders for \(selectedDay!.date.monthDayString())")
                                            .padding()
                                            .frame(maxWidth: .infinity)
                                            .background(.green)
                                            .shadow(color: .black.opacity(0.2), radius: 8, x: 5, y: 5)
                                            .overlay(
                                                // Inner shadow effect
                                                RoundedRectangle(cornerRadius: 0)
                                                    .stroke(Color.clear, lineWidth: 4)
                                                    .shadow(color: .white.opacity(0.8), radius: 10, x: -5, y: -5)
                                                    .clipShape(RoundedRectangle(cornerRadius: 0))
                                                    .blendMode(.overlay) // Overlay blend mode helps with the shadow effect
                                            )
                                        MonthlyActivityOnly(currentActivities: reminder)
                                            .padding(.horizontal)
                                    }
                                }
                            }
                            .transition(.move(edge: .leading))
                            
                        }
                        
                    }
                }
                
            }
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black)
        .cornerRadius(25, corners: [.topLeft, .topRight])
    }
    /// Groups activities by day of the month
    func groupActivitiesByDay(_ activities: [ActivityTaskModel]) -> [(key: Date, value: [ActivityTaskModel])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: activities) { activity in
            calendar.startOfDay(for: activity.startTime) // Normalize to remove time component
        }
        return grouped.sorted { $0.key < $1.key } // Sort by date (ascending)
    }
    
}

@Observable class ActivityManager {
    static let shared = ActivityManager() // Singleton instance
    
     var activityUpdated: Bool = false
    
    func notifyActivityAdded() {
        DispatchQueue.main.async {
            self.activityUpdated.toggle() // ✅ Triggers update when a new activity is added
        }
    }
}
