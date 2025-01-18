//
//  HistoryView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

import SwiftUI
import SwiftData

struct HistoryView: View {
    
    
    @State private var historyVModel = HistoryViewModel() // ViewModel for managing home view state
    @Environment(\.modelContext) private var modelContext // Access to SwiftData context
    @Query private var easyStrides: [EasyStride]
    @Query(filter: ActivityTaskModel.currentPredicate()) private var currentActivities: [ActivityTaskModel]
    @State private var navPage: CalendarNagivationPage = .week
    @State private var showTaskViewSheet = false
    var body: some View {
        ZStack {
            /*
            BackgroundColor()
            VStack {
                CalendarNavePageView(navPage: $navPage)
                if navPage == .week {
                    InfiniteWeeklyView(selectedDay: $historyVModel.selectedDay, weekStart: $historyVModel.weekStart, currentWeekOffset: $historyVModel.currentWeekOffset)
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
                                    HStack {
                                        Text("Curent")
                                            .foregroundStyle(.black)
                                        Image(systemName: "arrow.right.and.line.vertical.and.arrow.left")
                                        
                                            .padding( 5)
                                            .background(Capsule().fill(Color.black))
                                    }
                                    .padding(5)
                                    .background(Capsule())
                                }
                                
                                .transition(.move(edge: .trailing))
                            }
                            
                        }
                        .padding(.horizontal)
                        HStack(spacing: 8) {
                            ForEach(0..<7, id: \.self) { index in
                                ScalableTextView(bold: false, text: dayName(index: index), baseFontSize: 16, sizeMultiplier: 1.0, maxFontSize: 20)
                                    .frame(maxWidth: .infinity, maxHeight: 20)
                                    .foregroundColor(isWeekendDay(index: index) ? .red : .white)
                            }
                        }
                        .padding([.horizontal, .bottom])
                        InfiniteMonthlyView(weekStart: $historyVModel.weekStart, currentMonthOffset: $historyVModel.currentMonthOffset)
                    }
                    .transition(.scale(scale: 1, anchor: .center).combined(with: .opacity))
                }
                
            }
             */
        }
        .overlay(
            CreateAllActivitiesView(displayReminder: $showTaskViewSheet)
                .padding(),
            alignment: .bottomTrailing
            
        )
        .animation(.easeInOut, value: historyVModel.isWeeklyView)
        .toolbar(.hidden)
        .sheet(isPresented: $showTaskViewSheet) {
            TodayTasksView()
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
    @Environment(\.modelContext) private var modelContext // Access to SwiftData context
    @Binding var selectedDay: EasyStride?
    @Binding var weekStart: WeekStart
    @Binding var currentWeekOffset: Int
    @Query var days: [EasyStride]
    @Query var reminder: [ReminderDataModel]
    @State private var displayRemider = false
    @State private var displayRepeated = false
    @State private var currentDaySetIndex: Int = 0
    @State private var timer: Timer? = nil
    @State private var isPaused: Bool = false // Track if the auto-scrolling is paused
    @Query private var currentActivities: [ActivityTaskModel]
    private let gridItem = Array(repeating: GridItem(.flexible()), count: 4) // Define grid layout
    
    private let textGridItem = Array(repeating: GridItem(.flexible()), count: 1) // For non-emoji activities
    @State private var dismissCreateReminder: Bool = false // Track if the auto-scrolling is paused
    @State private var randomColor = Color.clear
    var filterMatchingReminders: [ReminderDataModel] {
        guard let selectedDay = selectedDay else {return []}
        let calendar = Calendar.current
        
        return reminder.filter { reminder in
            // Match dates
            calendar.isDate(reminder.startDate, inSameDayAs: selectedDay.date)
        }
    }
    var body: some View {
        GeometryReader { geometry in
            /*
            VStack {
                // Dynamic TabView, centered initially, moves to top when ScrollView appears
                TabView(selection: $currentDaySetIndex) {
                    ForEach(0..<daySets().count, id: \.self) { index in
                        WeekView(selectedDay: $selectedDay, days: daySets()[index], onDayTapped: runAutoScrolling)
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .frame(height: geometry.size.height * 0.26) // Dynamic height for the TabView (20% of the screen)
                .offset(y: selectedDay == nil || selectedDay?.activities.isEmpty == true ? (geometry.size.height / 2 - geometry.size.height * 0.2) : 0) // Center it first, move it to top
                .animation(.easeInOut, value: selectedDay) // Smooth animation to move the TabView
                
                // Conditionally show the ScrollView only when there is a selected day with activities
                if let selectedDay = selectedDay, !selectedDay.activities.isEmpty {
                    ScrollView(.vertical, showsIndicators: false) {
                        if filterMatchingReminders.count > 0 {
                            ScalableTextView(bold: true, text: "\(selectedDay.date.formatMonthDay()) Reminders", baseFontSize: 20, sizeMultiplier: 1.5, maxFontSize: 25)
                                .foregroundStyle(Color.purple)
                            
                        }
                        LazyVGrid(columns: textGridItem){
                            ForEach(filterMatchingReminders){ reminder in
                                //                                if !reminder.isEmoji {
                                //                                    HStack(spacing: 20) {
                                //                                        RoundedRectangle(cornerRadius: 10)
                                //                                            .fill(.purple)
                                //                                            .frame(width: 10)
                                //                                            .overlay {
                                //                                                RoundedRectangle(cornerRadius: 10)
                                //                                                    .stroke(Color.white, lineWidth: 2)
                                //                                            }
                                //                                        VStack(alignment: .leading) {
                                //                                            MainTextView(title: reminder.text,color: Color.white)
                                //                                                .lineLimit(2)
                                //                                                .strikethrough(reminder.status == .complete ? true : false)
                                //                                            SubTextView(title: getMonthAndYear(from: reminder.startDate),color: Color.white)
                                //                                            SubTextView(title: getTime(from: reminder.time ?? Date()),color: Color.white)
                                //                                        }
                                //                                        .frame(maxWidth: .infinity, alignment: .leading)
                                //                                        CheckBoxIconView(iconName:  reminder.status)
                                //                                            .colorMultiply(reminder.status == .complete ? Color.green : Color.white)
                                //                                                .onTapGesture {
                                //                                                    withAnimation {
                                //                                                        complate(reminder)
                                //                                                    }
                                //                                                }
                                //                                    }
                                //                                    .padding(10)
                                //                                    .background(.regularMaterial)
                                //                                    .cornerRadius(10)
                                //                                }
                                
                            }
                        }
                        .padding(.horizontal)
                        //                        LazyVGrid(columns: gridItem, alignment: .leading) {
                        //                            ForEach(filterMatchingReminders){ reminder in
                        //                                if reminder.isEmoji {
                        //                                    AddActivityCellView(activity: reminder.text, activeDelete: false, smallImage: false, clear: true)
                        //                                }
                        //
                        //                            }
                        //                        }
                        //                        .padding([.horizontal])
                        VStack(spacing: 20) {
                            ScalableTextView(bold: true, text: "\(selectedDay.date.formatMonthDay()) \(filterMatchingReminders.count > 0 ? "Activities" : "")", baseFontSize: 20, sizeMultiplier: 1.5, maxFontSize: 25)
                            WeeklyActivityEmojiText(secleted: selectedDay)
                            WeeklyListItem(days: days, secleted: selectedDay)
                        }
                    }
                    .frame(maxHeight: .infinity)
                    .transition(.scale)
                }
            }
            .frame(maxHeight: .infinity, alignment: .top) // Push everything to the top
            .onAppear {
                startAutoScroll() // Start auto-scrolling when the view appears
            }
            .onDisappear {
                stopAutoScroll() // Stop auto-scrolling when the view disappears
            }
            .onChange(of: days) { newV, oldV in
                print("newV \(newV)")
                print("oldV \(oldV)")
            }
            */
        }
        //        .sheet(isPresented: $displayRemider) {
        ////            CreateReminderView(dismiss: $dismissCreateReminder)
        //        }
        //        .overlay(
        //            CreateAllActivitiesView(displayRemider: $displayRemider)
        //                .padding(),
        //            alignment: .bottomTrailing
        //
        //        )
    }
    
    func complate(_ reminder: ReminderDataModel) {
        if reminder.status == .complete {
            let newItem = reminder
            newItem.status = .pending
        } else {
            let newItem = reminder
            newItem.status = .complete
        }
        saveContext()
    }
    // Save the context after any changes
    private func saveContext() {
        do {
            try modelContext.save()
            print("Context saved successfully!")
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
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
            if let savedDay = days.first(where: { $0.date.formatMonthDayYear() == date.formatMonthDayYear() }) {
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


// MARK: - InfiniteWeeklyView
//struct InfiniteWeeklyView: View {
//    @Binding var selectedDay: EasyStride?
//    @Binding var weekStart: WeekStart
//    @Binding var currentWeekOffset: Int
//    @State private var weeks: [Int] = Array(-5...5) // Optimized smaller range of weeks
//    let days: [EasyStride]
//    var body: some View {
//        TabView(selection: $currentWeekOffset) {
//            ForEach(weeks, id: \.self) { offset in
//                WeekView(weekOffset: offset, selectedDay: $selectedDay, weekStart: $weekStart, days: days)
//                    .tag(offset)
////                    .onAppear {
////                        // Append more weeks dynamically when reaching the last week
////                        if offset == weeks.last {
////                            addMoreWeeks(at: .end)
////                        }
////                        // Prepend weeks if reaching the first week
////                        if offset == weeks.first {
////                            addMoreWeeks(at: .start)
////                        }
////                    }
//            }
//        }
//        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
//        .padding(.horizontal)
//        .onAppear {
//            currentWeekOffset = 0 // Ensure we start on the current week
//        }
//    }
//
//    enum ScrollPosition {
//        case start
//        case end
//    }
//
//    private func addMoreWeeks(at position: ScrollPosition) {
//        let batchSize = 5 // Smaller batch size to reduce memory usage
//        switch position {
//        case .start:
//            let firstWeek = weeks.first ?? 0
//            weeks.insert(contentsOf: Array(firstWeek - batchSize..<firstWeek), at: 0)
//        case .end:
//            let lastWeek = weeks.last ?? 0
//            weeks.append(contentsOf: Array(lastWeek + 1...lastWeek + batchSize))
//        }
//    }
//}

// MARK: - InfiniteMonthlyView
struct InfiniteMonthlyView: View {
    //    @Binding var selectedDay: EasyStride?
    @Binding var weekStart: WeekStart
    @Binding var currentMonthOffset: Int
    @State private var months: [Int] = Array(-5...5) // Optimized smaller range of months
    @Query var days: [EasyStride]
    @Query var reminder: [ReminderDataModel]
    @Query private var routines: [RoutineDataModel]
    @State private var displayRemider = false
    @State private var displayRepeated = false
    @State private var dismissCreateReminder = false
    @Environment(\.modelContext) private var modelContext: ModelContext
    @Query private var currentActivities: [ActivityTaskModel]
    var body: some View {
        TabView(selection: $currentMonthOffset) {
            ForEach(months, id: \.self) { offset in
                MonthView(monthOffset: offset, weekStart: $weekStart, days: days, currentActivities: currentActivities, reminder: reminder, routines: routines)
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
        //        .overlay(
        //            CreateAllActivitiesView(displayRemider: $displayRemider)
        //                .padding(),
        //            alignment: .bottomTrailing
        //
        //        )
        //        .sheet(isPresented: $displayRepeated) {
        //            RepeatedActivityView()
        //        }
        //        .sheet(isPresented: $displayRemider) {
        //            CreateReminderView(dismiss: $dismissCreateReminder)
        //        }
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
//struct WeekView: View {
//    let weekOffset: Int
//    @Binding var selectedDay: EasyStride?
//    @Binding var weekStart: WeekStart
//    let days: [EasyStride]
//
//    var daysInWeek: [EasyStride] {
//        let startOfWeek = getStartOfWeek(weekOffset: weekOffset)
//
//        return (0..<7).map { offset in
//            let date = Calendar.current.date(byAdding: .day, value: offset, to: startOfWeek)!
//            if let saveDay = days.first(where: {$0.date.formatMonthDayYear() == date.formatMonthDayYear()}){
//                return saveDay
//            }
//            return EasyStride(date: date, dayOfMonth: Calendar.current.component(.day, from: date), status: Status.none, dateMarked: date)
//        }
//    }
//
//    var body: some View {
//        VStack() {
//            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)) {
//                ForEach(daysInWeek, id:\.self) { dayModel in
//                    WeekDayView(day: dayModel)
//                }
//            }
//        }
//    }
//
//    func determineDayBackground(dayModel: EasyStride) -> Color {
//        if Calendar.current.isDate(dayModel.date, inSameDayAs: selectedDay?.date ?? Date()) {
//            return Color.blue.opacity(0.7) // Highlight selected day
//        } else if dayModel.isToday {
//            return Color.green.opacity(0.7) // Highlight current day
//        } else {
//            return Color.clear // Default
//        }
//    }
//
//    func getStartOfWeek(weekOffset: Int) -> Date {
//        let calendar = Calendar.current
//        var startOfCurrentWeek: Date?
//
//        if weekStart == .sunday {
//            startOfCurrentWeek = calendar.dateInterval(of: .weekOfYear, for: Date())?.start
//        } else {
//            var modifiedCalendar = calendar
//            modifiedCalendar.firstWeekday = 2
//            startOfCurrentWeek = modifiedCalendar.dateInterval(of: .weekOfYear, for: Date())?.start
//        }
//
//        return calendar.date(byAdding: .weekOfYear, value: weekOffset, to: startOfCurrentWeek ?? Date()) ?? Date()
//    }
//}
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
                        if selectedDay != dayModel {
                            selectedDay = dayModel
                        } else {
                            selectedDay = nil
                            onDayTapped()
                        }
                        
//                        if !dayModel.activities.isEmpty {
//                            onDayTapped()
//                        }
                    }
                }
            }
        }
    }
}

struct MonthView: View {
    
    @Environment(\.modelContext) private var modelContext
    let monthOffset: Int
    @State private var selectedDay: EasyStride?
    @Binding var weekStart: WeekStart
    let days: [EasyStride]
    let currentActivities: [ActivityTaskModel]
    let reminder: [ReminderDataModel]
    let routines: [RoutineDataModel]
    @State var vModel = AddActivityModelView()
    private let gridItem = Array(repeating: GridItem(.flexible()), count: 4) // Define grid layout
    private let textGridItem = Array(repeating: GridItem(.flexible()), count: 1) // For non-emoji activities
    @State private var randomColor = Color.clear
    @State private var historyVModel = HistoryViewModel()
    @State private var showBottomSheet = false
    var filterMatchingReminders: [ReminderDataModel] {
        guard let selectedDay = selectedDay else {return []}
        let calendar = Calendar.current
        
        return reminder.filter { reminder in
            // Match dates
            calendar.isDate(reminder.startDate, inSameDayAs: selectedDay.date)
        }
    }
    
    
    var daysInMonth: [EasyStride] {
        let calendar = Calendar.current
        let startOfMonth = calendar.date(byAdding: .month, value: monthOffset, to: startOfCurrentMonth())!
        var monthDays: [EasyStride] = []
        
        // Get the range of days in the current month
        let range = calendar.range(of: .day, in: .month, for: startOfMonth)!
        let firstDayOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: startOfMonth))!
        
        // Determine how many empty days to prepend based on the first weekday of the month
        let startOfWeekday = startOfWeekDayForMonth(from: firstDayOfMonth)
        
        for _ in 0..<startOfWeekday {
            monthDays.append(EasyStride(date: Date(), dayOfMonth: nil, status: nil, dateMarked: nil))
        }
        
        // Append the actual days of the current month
        for day in range {
            let date = calendar.date(byAdding: .day, value: day - 1, to: firstDayOfMonth)!
            if let savedDay = days.first(where: { $0.date.isSameMonthAndYear(as: date) && $0.date.isSameDay(as: date) }) {
                monthDays.append(savedDay)
            } else {
                monthDays.append(EasyStride(date: date, dayOfMonth: day, status: Status.none, dateMarked: date))
            }
        }
        return monthDays
    }
    
    var body: some View {
        VStack {
            // Month grid display
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7)) {
                ForEach(daysInMonth, id: \.self) { dayModel in
                    MonthlyDayView(day: dayModel, selectedDay: $selectedDay)
                }
            }
            .padding(.horizontal)
            ZStack {
                if (filterList.isEmpty && filterMatchingReminders.isEmpty ){
                    Spacer()
                    ContentUnavailableView(" No activities", systemImage: "tray.and.arrow.down.fill", description: Text(""))
                } else {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 25) {
                            if selectedDay != nil{
                                if !filterMatchingReminders.isEmpty {
                                    VStack {
                                        SubHeaderTitleView(title: "\(selectedDay!.date.formatMonthDay())  Reminders")
                                            .padding()
                                            .frame(maxWidth: .infinity)
                                            .background(.thinMaterial)
                                            .shadow(color: .black.opacity(0.2), radius: 8, x: 5, y: 5)
                                            .overlay(
                                                // Inner shadow effect
                                                RoundedRectangle(cornerRadius: 0)
                                                    .stroke(Color.clear, lineWidth: 4)
                                                    .shadow(color: .white.opacity(0.8), radius: 10, x: -5, y: -5)
                                                    .clipShape(RoundedRectangle(cornerRadius: 0))
                                                    .blendMode(.overlay) // Overlay blend mode helps with the shadow effect
                                            )
                                        LazyVGrid(columns: textGridItem) {
                                            ForEach(filterMatchingReminders){ reminder in
                                                //                                                if !reminder.isEmoji {
                                                //                                                    HStack(spacing: 20) {
                                                //                                                        RoundedRectangle(cornerRadius: 10)
                                                //                                                            .fill(.purple)
                                                //                                                            .frame(width: 10)
                                                //                                                            .overlay {
                                                //                                                                RoundedRectangle(cornerRadius: 10)
                                                //                                                                    .stroke(Color.white, lineWidth: 2)
                                                //                                                            }
                                                //                                                        VStack(alignment: .leading) {
                                                //                                                            MainTextView(title: reminder.text,color: getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray))
                                                //                                                                .lineLimit(2)
                                                //                                                                .strikethrough(reminder.status == .complete ? true : false)
                                                //                                                            SubTextView(title: getMonthAndYear(from: reminder.startDate),color: getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray))
                                                //                                                            SubTextView(title: getTime(from: reminder.time ?? Date()),color: getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray))
                                                //                                                        }
                                                //                                                        .frame(maxWidth: .infinity, alignment: .leading)
                                                //                                                        CheckBoxIconView(iconName:  reminder.status)
                                                //                                                                .colorMultiply(reminder.status == .complete ? getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray) : Color.gray)
                                                //                                                                .onTapGesture {
                                                //                                                                    withAnimation {
                                                //                                                                        complate(reminder)
                                                //                                                                    }
                                                //                                                                }
                                                //                                                    }
                                                //                                                    .padding(12)
                                                //                                                    .background(Color(hex: reminder.colorHex) ?? randomColor)
                                                //                                                    .cornerRadius(10)
                                                //                                                    .onAppear {
                                                //                                                        randomColor = Color.random
                                                //                                                    }
                                                //                                                }
                                                
                                            }
                                        }
                                        .padding(.horizontal)
                                        .padding(.vertical, 10)
                                        .frame(maxWidth: .infinity)
                                        //                                        LazyVGrid(columns: gridItem, alignment: .leading) {
                                        //                                            ForEach(filterMatchingReminders){ reminder in
                                        //                                                if reminder.isEmoji {
                                        //                                                    AddActivityCellView(activity: reminder.activities, activeDelete: false, smallImage: true, clear: false)
                                        //                                                }
                                        //
                                        //                                            }
                                        //                                        }
                                        //                                        .padding([.horizontal])
                                        //                                        .frame(maxWidth: .infinity)
                                    }
                                    .padding(.bottom)
                                }
//                                if !(selectedDay?.activities.isEmpty)! {
//                                    VStack {
//                                        SubHeaderTitleView(title:(selectedDay?.date.monthDayString())!)
//                                        //                                        Text((selectedDay?.date.monthDayString())!)
//                                            .padding()
//                                            .frame(maxWidth: .infinity)
//                                            .background(.thinMaterial)
//                                            .shadow(color: .black.opacity(0.2), radius: 8, x: 5, y: 5)
//                                            .overlay(
//                                                // Inner shadow effect
//                                                RoundedRectangle(cornerRadius: 0)
//                                                    .stroke(Color.clear, lineWidth: 4)
//                                                    .shadow(color: .white.opacity(0.8), radius: 10, x: -5, y: -5)
//                                                    .clipShape(RoundedRectangle(cornerRadius: 0))
//                                                    .blendMode(.overlay) // Overlay blend mode helps with the shadow effect
//                                            )
//                                        LazyVGrid(columns: textGridItem) {
//                                            ForEach(selectedDay!.activities){ activity in
//                                                MainTextView(title:activity.text,color: getTextColor(for: Color(hex: activity.colorHex) ?? randomColor))
//                                                    .frame(maxWidth: .infinity, alignment: .leading)
//                                                    .padding()
//                                                    .background(Color(hex: activity.colorHex) ?? randomColor)
//                                                    .cornerRadius(10)
//                                                    .onAppear {
//                                                        randomColor = Color.random
//                                                    }
//                                                
//                                                
//                                            }
//                                            .padding(.horizontal)
//                                        }.frame(maxWidth: .infinity)
//                                        //                                        LazyVGrid(columns: gridItem, alignment: .leading) {
//                                        //                                            ForEach(selectedDay!.activitiesEmoji){ activity in
//                                        //
//                                        //                                                AddActivityCellView(activity: activity, activeDelete: false, smallImage: true, clear: false)
//                                        //
//                                        //                                            }
//                                        //                                        }.padding(.horizontal)
//                                        //                                            .frame(maxWidth: .infinity)
//                                    }
//                                }
                                
                                
                            } else {
                                ForEach(filterList, id: \.self) { activity in
                                    VStack(alignment: .leading, spacing: 10) {
                                        SubHeaderTitleView(title:activity.startTime.monthDayString())
                                            .padding()
                                            .frame(maxWidth: .infinity)
                                            .background(.thinMaterial)
                                            .shadow(color: .black.opacity(0.2), radius: 8, x: 5, y: 5)
                                            .overlay(
                                                // Inner shadow effect
                                                RoundedRectangle(cornerRadius: 0)
                                                    .stroke(Color.clear, lineWidth: 4)
                                                    .shadow(color: .white.opacity(0.8), radius: 10, x: -5, y: -5)
                                                    .clipShape(RoundedRectangle(cornerRadius: 0))
                                                    .blendMode(.overlay) // Overlay blend mode helps with the shadow effect
                                            )
                                        VStack(spacing: 15) {
                                            MonthlyActivityTextList(currentActivities: filterList, reminders: reminder, routines: routines, currentDay: nil, modelContext: modelContext)
                                                .padding(.horizontal)
                                        }
                                    }
                                    .padding(.bottom)
                                }
                            }
                            
                        }
                    }
                    
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.ultraThinMaterial)
            .onAppear(perform: {
                showBottomSheet = true
            })
            .cornerRadius(25, corners: [.topLeft, .topRight])
            
        }
        
        
        
    }
    func complate(_ reminder: ReminderDataModel) {
        if reminder.status == .complete {
            let newItem = reminder
            newItem.status = .pending
        } else {
            let newItem = reminder
            newItem.status = .complete
        }
        saveContext()
    }
    // Save the context after any changes
    private func saveContext() {
        do {
            try modelContext.save()
            print("Context saved successfully!")
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
        }
    }
    
    // Filter activities for the month the user is currently viewing based on the current month offset
    private var filterList: [ActivityTaskModel] {
        let currentDisplayedMonth = historyVModel.getStartOfMonth(monthOffset: monthOffset)
        return currentActivities.filter { $0.startTime.isSameMonthAndYear(as: currentDisplayedMonth)}
    }
    
    // Group the filtered activities by the full Date (instead of dayOfMonth)
//    private var orderedList: [(key: Date, value: [EasyStride])] {
//        let groupedByDate: [Date: [EasyStride]] = Dictionary(grouping: filterList, by: { $0.date })
//        
//        
//        return  groupedByDate.sorted(by: { $0.key > $1.key })
//    }
    
    //    // Helper function to group EasyStride objects by dayOfMonth
    //       private func groupedByDayOfMonth() -> [(key: Int, value: [EasyStride])] {
    //           let grouped = Dictionary(grouping: filterList) { $0.dayOfMonth ?? 0 }
    //           return grouped.sorted { $0.key < $1.key } // Sort by dayOfMonth
    //       }
    // Helper function to get the start of the current month
    func startOfCurrentMonth() -> Date {
        let calendar = Calendar.current
        return calendar.dateInterval(of: .month, for: Date())?.start ?? Date()
    }
    
    // Calculate the first weekday of the month
    func startOfWeekDayForMonth(from firstDayOfMonth: Date) -> Int {
        let calendar = Calendar.current
        var weekday = calendar.component(.weekday, from: firstDayOfMonth) - 1
        if weekStart == .monday, weekday == 0 {
            weekday = 6
        } else if weekStart == .monday {
            weekday -= 1
        }
        return weekday
    }
}

fileprivate struct MonthlyActivityTextList: View {
    let currentActivities: [ActivityTaskModel]
    let reminders: [ReminderDataModel]?
    let routines: [RoutineDataModel]?
    let currentDay: EasyStride?
    var modelContext: ModelContext
    
    private let textGridItem = Array(repeating: GridItem(.flexible()), count: 1)
    var body: some View {
        LazyVGrid(columns: textGridItem) {
                ForEach(currentActivities) { activity in
                    ActivityCellView(reminders: reminders, routines: routines, activity: activity, currentActivities: currentActivities, modelContext: modelContext, taskType: activity.taskType ?? .today, currentDay: currentDay, opacity: 9)
                }
            
        }
        .frame(maxWidth: .infinity)
    }
}
fileprivate struct BackToCurrentMonthButton:View {
    @Bindable var hVModel: HistoryViewModel
    var body: some View {
        Button{
            withAnimation {
                hVModel.currentMonthOffset = 0
                hVModel.currentWeekOffset = 0
            }
        }label: {
            HeaderIconView(iconName: AppConstants.IconNames.currentMonth)
        }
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

fileprivate struct WeeklyActivityEmojiText: View {
    @State var vModel = AddActivityModelView()
    var secleted: EasyStride?
    
    private let gridItem:[GridItem] = Array(repeating: GridItem(.flexible()), count: 1)
    
    var body: some View {
        LazyVGrid(columns: gridItem) {
            // Only show non-emoji activities for the selected day
            //            ForEach(secleted?.activities.filter { !vModel.isEmoji($0.name) } ?? [], id: \.self) { activity in
            //                MainTextView(title: activity.name)
            //                    .padding()
            //                    .frame(maxWidth: .infinity, alignment: .leading)
            //                    .background(.regularMaterial)
            //                    .cornerRadius(10)
            //            }
        }
        .padding(.horizontal)
    }
}


fileprivate struct WeeklyListItem: View {
    @State var vModel = AddActivityModelView()
    var days: [EasyStride]
    var secleted: EasyStride?
    
    private let gridItem:[GridItem] = Array(repeating: GridItem(.flexible()), count: 3)
    
    var body: some View {
        LazyVGrid(columns: gridItem) {
            // Only show activities for the selected day
            //            ForEach(selectedDayActivities?.activitiesEmoji ?? []) { activity in
            //                AddActivityCellView(activity: activity, activeDelete: false, smallImage: false, clear: true)
            //            }
        }
    }
    
    // Function to filter the activities based on the selected day
    private var selectedDayActivities: EasyStride? {
        guard let selected = secleted else { return nil }
        return days.first(where: { Calendar.current.isDate($0.date, inSameDayAs: selected.date) })
    }
}


#Preview {
    HistoryView()
}
struct VerticalTextView: View {
    let text: String
    
    var body: some View {
        VStack {
            // For each character in the string, create a Text view
            ForEach(Array(text), id: \.self) { character in
                Text(String(character))
            }
        }
    }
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
