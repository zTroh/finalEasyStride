import SwiftUI
import SwiftData

struct MonthView: View {
    let monthOffset: Int
    let weekStart: WeekStart
    let routines: [RoutineDataModel]
    let activities: [ActivityTaskModel]
	let categoryUUIDString: UUID?

    @State private var selectedDay: EasyStride?
    @State private var computedDaysInMonth: [EasyStride] = [] // ✅ Computed month days
    @State private var showSheet = true
    @State private var startingOffset: CGFloat = 0
    @State private var currentDragOffset: CGFloat = 0
    @State private var endingDragOffset: CGFloat = 0
    
    @Query private var days: [EasyStride] // ✅ Live query for saved EasyStride
    
    // MARK: - Initializer
    init(monthOffset: Int, weekStart: WeekStart, routines: [RoutineDataModel], activities: [ActivityTaskModel],categoryUUIDString: UUID? ) {
        self.monthOffset = monthOffset
        self.weekStart = weekStart
        self.routines = routines
        self.activities = activities
		self.categoryUUIDString = categoryUUIDString
		self._days = Query(
			filter: EasyStride
				.filterList(
					monthOffset: monthOffset,
					categoryId: categoryUUIDString
				)
		)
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
        ZStack {
        
            GeometryReader { geometry in
				if #available(iOS 26.0, *) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7)) {
                        ForEach(computedDaysInMonth, id: \.id) { dayModel in
                            ReusableDayView(day: dayModel, selectedDay: $selectedDay, activities: activities, routines: routines,useCircleIndicator: true,
                                            allowDeselectOnTap: true)
                        }
                    }
                    .padding(.top, 50)
                    .padding(.horizontal)
                    .frame(maxWidth: .infinity)
                } else {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7)) {
                        ForEach(computedDaysInMonth, id: \.id) { dayModel in
                            ReusableDayView(day: dayModel, selectedDay: $selectedDay, activities: activities, routines: routines,useCircleIndicator: true,
                                            allowDeselectOnTap: true)
                        }
                    }
                    .padding(.horizontal)
                    .frame(maxWidth: .infinity)
                }

            
            }
            .customBottomSheet(
                isPresented: $showSheet,
                selectedDay: $selectedDay,
                title:selectedDay != nil ? "\(selectedDay?.date.formatMonthDay() ?? "")" : "Completed activities"
            ) {
                        MonthViewActivitySheet(monthOffset: monthOffset, selectedDay: $selectedDay)
                    }
            

        }
        .onAppear(perform: computeDaysInBackground)
        .ignoresSafeArea(edges: .bottom)
    }
    
    // MARK: - Compute Days in Background

	/// Computes the set of day models to render for the visible month on a background task,
	/// then publishes the result back to the main actor for rendering.
	///
	/// Behavior:
	/// - Determines the first day and the total range of days for the month represented by `monthOffset`
	///   relative to the current month.
	/// - Builds a dictionary of already-saved `EasyStride` instances (from the live `@Query`) keyed by
	///   their normalized date string (yyyy-MM-dd) for fast lookup.
	/// - Prepends placeholder `EasyStride` entries to align the first day of the month under the correct
	///   weekday column based on the configured `weekStart`.
	/// - For each day in the month:
	///   - If a saved `EasyStride` exists for that date, it is reused.
	///   - Otherwise, a new `EasyStride` is created with sensible defaults (`dayOfMonth`, `.none` status, and `dateMarked`).
	/// - The resulting array is assigned to `computedDaysInMonth` on the main actor.
	///
	/// Concurrency:
	/// - Runs the computation on a background `Task` with `.background` priority.
	/// - Uses `await MainActor.run` to safely update `computedDaysInMonth` for UI consumption.
	///
	/// Dependencies and Assumptions:
	/// - Relies on `Calendar.current` for date arithmetic and `weekStart` to determine weekday alignment.
	/// - Uses a shared `DateFormatter` (`yyyy-MM-dd`, en_US_POSIX) to produce stable dictionary keys.
	/// - Reads from `days` (a live `@Query` of `EasyStride`) to merge persisted day data.
	/// - Assumes `EasyStride` has properties: `id`, `date`, `dayOfMonth`, `status`, and `dateMarked`,
	///   and that `Status.none` represents an unmarked day.
	///
	/// Side Effects:
	/// - Updates `computedDaysInMonth`, which drives the grid rendering of the calendar.
	///
	/// Failure Handling:
	/// - Silently returns without updating state if the month dates or range cannot be computed.
    private func computeDaysInBackground() {
        Task(priority: .background) {
            let calendar = Calendar.current
            guard let startOfMonth = calendar.date(byAdding: .month, value: monthOffset, to: startOfCurrentMonth()),
                  let firstDayOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: startOfMonth)),
                  let range = calendar.range(of: .day, in: .month, for: startOfMonth) else {
                return
            }
            
            let savedDaysDict: [String: EasyStride] = {
                let formatter = MonthView.dateFormatter
                let grouped = Dictionary(grouping: days, by: { formatter.string(from: $0.date) })
                return grouped.compactMapValues { group in
                    group.max(by: { ($0.dateMarked ?? $0.date) < ($1.dateMarked ?? $1.date) })
                }
            }()
            
            var monthDays: [EasyStride] = []
            
            let startOfWeekday = startOfWeekDayForMonth(from: firstDayOfMonth)
            for _ in 0..<startOfWeekday {
                monthDays.append(EasyStride(date: Date(), dayOfMonth: nil, status: nil, dateMarked: nil))
            }
            
            for day in range {
                guard let date = calendar.date(byAdding: .day, value: day - 1, to: firstDayOfMonth) else { continue }
                let key = MonthView.dateFormatter.string(from: date)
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

#Preview {
    MonthView(
        monthOffset: 0,
        weekStart: .sunday,
        routines: [],
        activities: [],
        categoryUUIDString: nil
    )
}
