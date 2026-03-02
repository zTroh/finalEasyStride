//
//  HistoryViewModel.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/29/24.
//

import SwiftUI
import SwiftData

@Observable class HistoryViewModel {
    var isWeeklyView = true
    var selectedDay: EasyStride?
    var currentWeekOffset: Int = 0
    var currentMonthOffset: Int = 0
    let calendar = Calendar.current
    let settingViewModel: SettingViewModel

    init(settingViewModel: SettingViewModel) {
        self.settingViewModel = settingViewModel
    }
    func headerTitle(navPage: CalendarNavigationPage) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium

        if navPage == .week {
            let startOfWeek = getStartOfWeek(weekOffset: currentWeekOffset)
            return "\(dateFormatter.string(from: startOfWeek))"
        } else {
            let startOfMonth = getStartOfMonth(monthOffset: currentMonthOffset)
            dateFormatter.dateFormat = "MMMM yyyy"
            return dateFormatter.string(from: startOfMonth)
        }
    }

    func headerTitleDate() -> Date {
        return getStartOfWeek(weekOffset: currentWeekOffset)
    }
    
    // Helper function to get the start of the week for weekly view
    func getStartOfWeek(weekOffset: Int) -> Date {
        var startOfCurrentWeek: Date?
        if settingViewModel.weekStart == .sunday {
            startOfCurrentWeek = calendar.dateInterval(of: .weekOfYear, for: Date())?.start
        } else {
            var modifiedCalendar = calendar
            modifiedCalendar.firstWeekday = 2 // Monday
            startOfCurrentWeek = modifiedCalendar.dateInterval(of: .weekOfYear, for: Date())?.start
        }
        return calendar.date(byAdding: .weekOfYear, value: weekOffset, to: startOfCurrentWeek ?? Date()) ?? Date()
    }

    // Helper function to get the start of the current month for monthly view
    func getStartOfMonth(monthOffset: Int) -> Date {
        let currentMonthStart = calendar.dateInterval(of: .month, for: Date())?.start ?? Date()
        return calendar.date(byAdding: .month, value: monthOffset, to: currentMonthStart) ?? Date()
    }
    func resetOffsets() {
           currentMonthOffset = 0
           currentWeekOffset = 0
       }
    private static let dayFormatter: DateFormatter = {
          let formatter = DateFormatter()
          formatter.locale = Locale.current
          return formatter
      }()

      func dayName(index: Int) -> String {
          var weekdaySymbols = Self.dayFormatter.shortStandaloneWeekdaySymbols!
          if settingViewModel.weekStart == .monday {
              weekdaySymbols.append(weekdaySymbols.removeFirst())
          }
          return weekdaySymbols[index]
      }

      func isWeekendDay(index: Int) -> Bool {
          return settingViewModel.weekStart == .sunday ? (index == 0 || index == 6) : (index == 5 || index == 6)
      }
}  

/// Manages auto-scrolling logic for `InfiniteWeeklyView`
@Observable class AutoScrollManager {
    private var timer: Timer?
    private var isPaused: Bool = false
    private var callback: (() -> Void)?

    /// Starts auto-scrolling with a provided update function
    func start(_ updateCallback: @escaping () -> Void) {
        stop() // Ensure no multiple timers exist
        self.callback = updateCallback
        timer = Timer.scheduledTimer(withTimeInterval: 2.5, repeats: true) { _ in
            DispatchQueue.main.async {
                self.callback?()
            }
        }
        isPaused = false
    }

    /// Stops the auto-scrolling
    func stop() {
        timer?.invalidate()
        timer = nil
    }

    /// Pauses auto-scrolling
    func pause() {
        stop()
        isPaused = true
    }

    /// Resumes auto-scrolling if paused
    func resume() {
        if isPaused {
            start(callback ?? {})
        }
    }

    /// Toggles between pause and resume
    func toggle() {
        isPaused ? resume() : pause()
    }
}

/// Manages the months dynamically for the InfiniteMonthlyView
@Observable class MonthManager {
    var months: [Int] = Array(-10...10) // Initial optimized range
    private let batchSize: Int = 5 // Optimized batch size for reduced memory usage

    /// Handles dynamic month loading when scrolling reaches the edges
    func handleMonthAppearance(offset: Int) {
        if offset == months.last {
            addMoreMonths(at: .end)
        }
        if offset == months.first {
            addMoreMonths(at: .start)
        }
    }

    /// Dynamically appends or prepends months
    private func addMoreMonths(at position: ScrollPosition) {
        switch position {
        case .start:
            let firstMonth = months.first ?? 0
            months.insert(contentsOf: Array((firstMonth - batchSize)..<firstMonth), at: 0)
        case .end:
            let lastMonth = months.last ?? 0
            months.append(contentsOf: Array((lastMonth + 1)...(lastMonth + batchSize)))
        }
    }

    enum ScrollPosition {
        case start
        case end
    }
}


