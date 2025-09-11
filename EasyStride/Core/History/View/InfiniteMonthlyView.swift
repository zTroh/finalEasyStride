//
//  InfiniteMonthlyView.swift
//  EasyStride
//
//  Created by Zlanny on 8/13/25.
//

import SwiftUI
import SwiftData

// MARK: - InfiniteMonthlyView
struct InfiniteMonthlyView: View {
    // MARK: - Environment Objects
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(MonthManager.self) private var monthManager: MonthManager
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    @Environment(\.modelContext) private var modelContext: ModelContext    // MARK: - Caching
  

    // MARK: - Bindings
    @Binding var showTaskViewSheet: Bool
    
    // MARK: - State
    @State var historyVModel: HistoryViewModel
    @State private var routines: [RoutineDataModel] = []
    @State private var activitiesCache: [Int: ActivityCacheItem] = [:] // [MonthOffset: RoutineCacheItem]
    @State private var isFetching = false
    @State private var selectedOffset: Int? = nil
    @Namespace private var glassNamespace
    // MARK: - Properties
    private let maxCacheSize = 10
    
    var body: some View {
        ZStack {
            VStack {
                dayHeaderView()
                TabView(selection: $historyVModel.currentMonthOffset) {
                    ForEach(monthManager.months, id: \.self) { offset in
                        MonthView(monthOffset: offset, weekStart: settingVModel.weekStart, routines: routines, activities: avtivitiesForMonth(offset: offset))
                            .onAppear {
                                prefetchActivitiesIfNeeded(for: offset)
                            }
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .onChange(of: historyVModel.currentMonthOffset) { _, newValue in
                    monthManager.handleMonthAppearance(offset: newValue)
                    prefetchActivitiesIfNeeded(for: newValue)
                }

                .sheet(isPresented: $showTaskViewSheet) {
                    
                } content: {
                    if #available(iOS 20.6, *) {
                        TodayTasksView(mainVModel: mainVModel, settingVModel: settingVModel, historyVModel: historyVModel, colorScheme: colorScheme, modelContext: modelContext, autoOpenAddActivity: true)
                            .navigationTransition(.zoom(sourceID: "taskGlassNamespace", in: glassNamespace))
                    } else {
                        TodayTasksView(mainVModel: mainVModel, settingVModel: settingVModel, historyVModel: historyVModel, colorScheme: colorScheme, modelContext: modelContext, autoOpenAddActivity: true)
                    }
                }
                
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .overlay(alignment: .bottomTrailing, content: {
            if #available(iOS 20.6, *) {
                CreateAllActivitiesView(displayReminder: $showTaskViewSheet, settingVModel: settingVModel, color: settingVModel.selectedAccentColor)
                    .padding()
                    .matchedTransitionSource(id: "taskGlassNamespace", in: glassNamespace)
            }
        })

        
    }
    @ViewBuilder
    private func dayHeaderView() -> some View {
        HStack(spacing: 8) {
            ForEach(0..<7, id: \.self) { index in
                ScalableTextView(
                    bold: false,
                    text: historyVModel.dayName(index: index),
                    baseFontSize: 20,
                    sizeMultiplier: 1.0,
                    maxFontSize: 24
                )
                .frame(maxWidth: .infinity, maxHeight: 20)
                .foregroundColor(
                    (
                        historyVModel
                            .isWeekendDay(index: index) && settingVModel
                            .colorOfTheWeekEnd) ? settingVModel.selectedAccentColor : settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel
                        .backgroundColor() == .dark ? .white : .black
                )
            }
        }
        .padding([.horizontal])
    }
    
    private func prefetchActivitiesIfNeeded(for offset: Int) {
        // ✅ Skip if cache is fresh
        if let cached = activitiesCache[offset], !Self.isCacheStale(cached.timestamp) {
            return
        }
        
        // ✅ Prevent overlapping fetches
        guard !isFetching else { return }
        isFetching = true
        
        Task(priority: .background) {
            let calendar = Calendar.current
            guard let startOfMonth = calendar.date(byAdding: .month, value: offset, to: Date()) else {
                await MainActor.run { self.isFetching = false }
                return
            }
            
            let start = calendar.date(from: calendar.dateComponents([.year, .month], from: startOfMonth)) ?? Date()
            let end = calendar.date(byAdding: .month, value: 1, to: start) ?? Date()
            
            // Define SwiftData descriptors
            let activityDescriptor = FetchDescriptor<ActivityTaskModel>(
                predicate: #Predicate { $0.startDate >= start && $0.startDate < end && $0.isDeletedString == "notDeleted"},
                sortBy: [SortDescriptor(\.startDate)]
            )
            
            let routinesDescriptor = FetchDescriptor<RoutineDataModel>(
                predicate: #Predicate { $0.isDeletedString == "notDeleted" },
                sortBy: [SortDescriptor(\.startDate)]
            )
            
            do {
                // ✅ Perform SwiftData fetch on background thread
                let fetchedActivities = try self.modelContext.fetch(activityDescriptor)
                let fetchedRoutines = try self.modelContext.fetch(routinesDescriptor)
                
                let item = ActivityCacheItem(activities: fetchedActivities, timestamp: Date())
                
                // ✅ Safely update UI state from main thread only if data changed
                await MainActor.run {
                    if self.routines != fetchedRoutines {
                        self.routines = fetchedRoutines
                    }
                    if let cached = self.activitiesCache[offset] {
                        if cached.activities != item.activities {
                            if self.activitiesCache.count >= self.maxCacheSize {
                                Self.removeOldestCacheEntry(from: &self.activitiesCache)
                            }
                            self.activitiesCache[offset] = item
                        }
                    } else {
                        if self.activitiesCache.count >= self.maxCacheSize {
                            Self.removeOldestCacheEntry(from: &self.activitiesCache)
                        }
                        self.activitiesCache[offset] = item
                    }
                    self.isFetching = false
                }
            } catch {
                await MainActor.run {
                    print("❌ Failed to fetch activities: \(error.localizedDescription)")
                    self.isFetching = false
                }
            }
        }
    }
    
    
    private static func isCacheStale(_ timestamp: Date) -> Bool {
        Date().timeIntervalSince(timestamp) > 60 * 60 * 24 // older than 1 day
    }
    
    private static func removeOldestCacheEntry(from cache: inout [Int: ActivityCacheItem]) {
        if let oldestKey = cache.min(by: { $0.value.timestamp < $1.value.timestamp })?.key {
            cache.removeValue(forKey: oldestKey)
        }
    }
    private func avtivitiesForMonth(offset: Int) -> [ActivityTaskModel] {
        return activitiesCache[offset]?.activities ?? []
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
        if settingVModel.weekStart == .monday {
            // Adjust for Monday-first calendars.
            weekday = weekday == 0 ? 6 : weekday - 1
        }
        return weekday
    }
    
    
}

#Preview {
    InfiniteMonthlyView(
        showTaskViewSheet: .constant(false),
        historyVModel: HistoryViewModel(settingViewModel: SettingViewModel())
    )
}

// MARK: - RoutineCacheItem
private struct ActivityCacheItem {
    let activities: [ActivityTaskModel]
    let timestamp: Date
}

