//
//  MonthViewActivitySheet.swift
//  EasyStride
//
//  Created by Zlanny on 8/13/25.
//

import SwiftUI
import SwiftData
import CoreData
import SwiftUINavigationTransitions

struct MonthViewActivitySheet: View {
    // MARK: Environment & Dependencies
    @Environment(\.modelContext) private var modelContext
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    // MARK: Input Parameters
    let monthOffset: Int
    @Binding var selectedDay: EasyStride?
	@Binding var categoryId: CategoryModel?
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
    
    private var bottomSafeAreaInset: CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first(where: { $0.isKeyWindow })?.safeAreaInsets.bottom ?? 0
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
                                RoundedRectangle(cornerRadius: 22)
                                    .fill(.clear)
                                    .frame(
                                        height: bottomSafeAreaInset + 120) // space for safe area / interaction buffer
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
                            LazyVStack(spacing: AppConstants.Spacing.small) {
                                CalendarActivitySectionView(
                                    title: "Reminders",
                                    activities: reminders,
                                    type: .reminder,
                                    date: selectedDay?.date,
                                    color: settingVModel.selectedAccentColor,selectedDay: selectedDay,calendarNagivationPage: .month
                                )
                                VStack(spacing: AppConstants.Spacing.small) {
                                    if !routines.isEmpty {
                                        CalendarActivitySectionView(title: "Routines", activities: routines, type: .routine, date: selectedDay?.date,color: settingVModel.selectedAccentColor,selectedDay: selectedDay,calendarNagivationPage: .month)
                                        
                                    }
                                    if !defaultRoutines.isEmpty {
                                        CalendarDefaultSectionView(
                                            title: "Routines",
                                            activities: defaultRoutines,
                                            date: selectedDay?.date,
                                            color: settingVModel.selectedAccentColor,
                                            showTitle: routines.isEmpty,
                                            calendarNagivationPage: .month
                                        )
                                    }

                                }
                                CalendarActivitySectionView(
                                    title: "Spontaneous Activities",
                                    activities: activitiesWithNoTask,
                                    type: .today,
                                    date: selectedDay?.date,
                                    color: settingVModel.selectedAccentColor,selectedDay: selectedDay,calendarNagivationPage: .month
                                )
                                RoundedRectangle(cornerRadius: 22)
                                    .fill(.clear)
                                    .frame(
                                        height: bottomSafeAreaInset + 120) // space for safe area / interaction buffer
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
                predicate: ActivityTaskModel.allComplatedActivitiesList(referenceDate: referenceDate, categoryId: categoryId?.id)
            )
            
            let allActivitiesDescriptor = FetchDescriptor<ActivityTaskModel>(
				predicate: ActivityTaskModel.returnAllAvtivity(categoryId: categoryId?.id),
                sortBy: [SortDescriptor(\.complationTime, order: .reverse)]
            )
            let allRoutinesDescriptor = FetchDescriptor<RoutineDataModel> (
                predicate: RoutineDataModel.returnAllRoutines(categoryId: categoryId?.id)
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

#Preview {
	MonthViewActivitySheet(
		monthOffset: 0,
		selectedDay: .constant(nil),
		categoryId: .constant(nil)
	)
}

/// 📌 **Empty State View**
fileprivate struct EmptyStateView: View {
    @Binding var selectedDay: EasyStride?
    var enableVibration: Bool = true
    var color: Color
    var callback: () -> Void
    var body: some View {
        ContentUnavailableView(
            "No \(selectedDay == nil ? "completed" : "") activities for \(selectedDay?.date.formatMonthDay() ?? "")",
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

