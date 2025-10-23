//
//  HistoryView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

import SwiftUI
import SwiftUINavigationTransitions

struct CalendarMainView: View {
    // MARK: - State
    @State private var path: [CalendarNavigationPage] = []
//    @State private var showTaskViewSheet = false
    @State private var monthManager = MonthManager()
    
    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                CalendarWeeklyMainView(path: $path)
            }
            .navigationDestination(for: CalendarNavigationPage.self) { page in
                if page == .month {
                    CalendarMainMonthView(path: $path)
                        .environment(monthManager)
                }
            }
        }
        .navigationTransition(.slide)
    }
    
}

#Preview {
    
    CalendarMainView()
}



// MARK: - View State Enum

