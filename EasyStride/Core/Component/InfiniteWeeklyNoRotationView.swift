//
//  InfiniteWeeklyNoRotationView.swift
//  EasyStride
//
//  Created by Zlanny on 2/1/25.
//

import SwiftUI

// how to call the InfiniteWeeklyNoRotationView
//   InfiniteWeeklyNoRotationView(selectedDay: $historyVModel.selectedDay, weekStart: $historyVModel.weekStart, currentWeekOffset: $historyVModel.currentWeekOffset, days: easyStrides)

//struct InfiniteWeeklyNoRotationView: View {
//    @Binding var selectedDay: EasyStride?
//        @Binding var weekStart: WeekStart
//        @Binding var currentWeekOffset: Int
//        @State private var weeks: [Int] = Array(-5...5) // Optimized smaller range of weeks
//        let days: [EasyStride]
//        var body: some View {
//            TabView(selection: $currentWeekOffset) {
//                ForEach(weeks, id: \.self) { offset in
//                    WeekNoRotationView(weekOffset: offset, selectedDay: $selectedDay, weekStart: $weekStart, days: days)
//                        .tag(offset)
//                        .onAppear {
//                            // Append more weeks dynamically when reaching the last week
//                            if offset == weeks.last {
//                                addMoreWeeks(at: .end)
//                            }
//                            // Prepend weeks if reaching the first week
//                            if offset == weeks.first {
//                                addMoreWeeks(at: .start)
//                            }
//                        }
//                }
//            }
//            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
//            .padding(.horizontal)
//            .onAppear {
//                currentWeekOffset = 0 // Ensure we start on the current week
//            }
//        }
//    
//        enum ScrollPosition {
//            case start
//            case end
//        }
//    
//        private func addMoreWeeks(at position: ScrollPosition) {
//            let batchSize = 5 // Smaller batch size to reduce memory usage
//            switch position {
//            case .start:
//                let firstWeek = weeks.first ?? 0
//                weeks.insert(contentsOf: Array(firstWeek - batchSize..<firstWeek), at: 0)
//            case .end:
//                let lastWeek = weeks.last ?? 0
//                weeks.append(contentsOf: Array(lastWeek + 1...lastWeek + batchSize))
//            }
//        }
//}

//
//#Preview {
//    InfiniteWeeklyNoRotationView()
//}
// MARK: - WeekView
//fileprivate struct WeekNoRotationView: View {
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
//                    WeekDayView(day: dayModel, selectedDay: $selectedDay, activities: act){
//
//                    }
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
