//
//  CalendarActivitySectionView.swift
//  EasyStride
//
//  Created by Zlanny on 4/26/25.
//

import SwiftUI

struct CalendarActivitySectionView: View {
    let title: String
    let activities: [ActivityTaskModel]
    let type: TaskType
    let date: Date?
    var color: Color
    var selectedDay: EasyStride?
    var calendarNagivationPage: CalendarNavigationPage
    @Environment(\.modelContext) private var modelContext // Inject ModelContext
    
    var body: some View {
        if activities.isEmpty { return AnyView(EmptyView()) } // Avoid unnecessary rendering
        
        return AnyView(
            HStack(alignment: .top, spacing: 15) {
                if calendarNagivationPage == .month && selectedDay == nil {
                    // 📍 Vertical timeline UI (circle + line)
                    VStack( spacing: 0) {
                        SubHeaderIconView(iconName: "\(date?.formatDay() ?? title).circle")
                        RoundedRectangle(cornerRadius: 20)
                            .fill(LinearGradient(
								gradient: Gradient(colors: [Color.blue, Color.purple]), // Default gradient.
							 startPoint: .leading,
							 endPoint: .trailing
						 ))
                            .frame(width: 2) // Adjusted height for better spacing
                    }
                }
                // 📍 Activity List Content
                VStack(alignment: .leading, spacing: 15) {
                    SubHeaderTextView(title: date != nil ? title : "\(activities.first?.startDate.formatMonthDay() ?? "")")
                    
                    // 🔹 Uses `LazyVStack` for better performance with large lists
                    if type == .today {
                        CalendarComplatedActivityListView(
                            currentActivities: activities,
                            calendarNagivationPage: calendarNagivationPage
                        )
                            .padding(.bottom)
                            .transition(.opacity)
                    } else {
                        CalendarSelectedListView(currentActivities: activities, date: date, calendarNagivationPage: calendarNagivationPage)
                            .padding(.bottom)
                            .transition(.opacity)
                    }
                }
            }
                .animation(.easeInOut, value: activities.count) // Smooth animation when items change
        )
    }
}

//#Preview {
//    CalendarActivitySectionView()
//}
