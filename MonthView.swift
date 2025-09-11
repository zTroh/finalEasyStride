
import SwiftUI
import SwiftData

struct MonthView: View {
    let monthOffset: Int
    let weekStart: WeekStart
    let routines: [RoutineDataModel]
    let activities: [ActivityTaskModel]
    
    @State private var selectedDay: EasyStride?
    @State private var computedDaysInMonth: [EasyStride] = [] // ✅ Computed month days
    @State private var showSheet = true
    @State private var startingOffset: CGFloat = 0
    @State private var currentDragOffset: CGFloat = 0
    @State private var endingDragOffset: CGFloat = 0
    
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
        ZStack {
        
            GeometryReader { geometry in
                if #available(iOS 20.6, *) {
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
                title:selectedDay != nil ? "\(selectedDay?.date.formatMonthDay() ?? "") activities" : "Complated activities"
            ) {
                        MonthViewActivitySheet(monthOffset: monthOffset, selectedDay: $selectedDay)
                    }
            

        }
        .onAppear(perform: computeDaysInBackground)
        .ignoresSafeArea(edges: .bottom)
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

#Preview {
    MonthView(
        monthOffset: 0,
        weekStart: .sunday,
        routines: [],
        activities: []
    )
}

