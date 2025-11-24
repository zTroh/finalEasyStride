//
//  WeeklyViewActivitySheet.swift
//  EasyStride
//
//  Created by Zlanny on 8/2/25.
//

import SwiftUI
import SwiftData

struct WeeklyViewActivitySheet: View {
    @Query var allActivities: [ActivityTaskModel] // ✅ Directly uses @Query for real-time updates
    @Query var allDefaultRoutines: [RoutineDataModel]
    
    // MARK: - Bindings
    @Bindable var settingVModel: SettingViewModel
    @Binding var selectedDay: EasyStride?
	@Binding var categoryId: CategoryModel?

    // MARK: - Properties
    var modelContext: ModelContext
    var weekStart: WeekStart
    
    @State private var reminders: [ActivityTaskModel] = []
    @State private var routines: [ActivityTaskModel] = []
    @State private var regularActivities: [ActivityTaskModel] = []
    @State private var defaultRoutines: [RoutineDataModel] = []
    @State private var viewState: ActivityViewState = .loading
    
    var callback: () -> Void
    
    init(settingVModel: SettingViewModel, selectedDay: Binding<EasyStride?>,categoryId: Binding<CategoryModel?>, modelContext: ModelContext, weekStart: WeekStart, callback: @escaping () -> Void) {
        self._allActivities = Query(filter: ActivityTaskModel.returnWeekActivities(for: weekStart,categoryId: categoryId.wrappedValue?.id))
        self._allDefaultRoutines =  Query(filter: RoutineDataModel.returnAllRoutines(categoryId: categoryId.wrappedValue?.id))
        self.settingVModel = settingVModel
        self._selectedDay = selectedDay
		self._categoryId = categoryId
        self.modelContext = modelContext
        self.weekStart = weekStart
        self.callback = callback
    }
    
    var body: some View {
        ZStack {
            switch viewState {
            case .loading:
                ProgressView("Loading activities...")
                    .progressViewStyle(CircularProgressViewStyle())
            case .empty:
                Spacer()
                ContentUnavailableView("No activities for \(selectedDay?.date.formatMonthDay() ?? "")",
                                       systemImage: "tray.and.arrow.down.fill",
									   description: Text(settingVModel.isAutoScrollEnabled ? "Tap to hide sheet" : "")).foregroundStyle(
										settingVModel.selectedAccentColor
									   )
                    .onTapGesture {
                        if settingVModel.inAppHaptics {
                            triggerVibration(for: .impactOccurred)
                        }
                        selectedDay = nil
                        callback()
                    }
                
            case .loaded:
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: AppConstants.Spacing.small) {
                        if !reminders.isEmpty {
                            CalendarActivitySectionView(title: "\((selectedDay?.date.formatMonthDay() ?? "") + " Reminders")", activities: reminders, type: .reminder, date: selectedDay?.date, color: settingVModel.selectedAccentColor, calendarNagivationPage: .week)
                        }
                        VStack(spacing: 0) {
                            if !routines.isEmpty {
                                CalendarActivitySectionView(title: "\((selectedDay?.date.formatMonthDay() ?? "") + " Routines")", activities: routines, type: .routine, date: selectedDay?.date, color: settingVModel.selectedAccentColor, calendarNagivationPage: .week)
                                
                            }
                            if !defaultRoutines.isEmpty {
                                CalendarDefaultSectionView(
                                    title: "\((selectedDay?.date.formatMonthDay() ?? "") + " Routines")",
                                    activities: defaultRoutines,
                                    date: selectedDay?.date,
                                    color: settingVModel.selectedAccentColor,
                                    showTitle: routines.isEmpty,
                                    calendarNagivationPage: .week
                                )
                            }
                        }
                        if !regularActivities.isEmpty {
                            CalendarActivitySectionView(title: "\((selectedDay?.date.formatMonthDay() ?? "") + " Spontaneous")", activities: regularActivities, type: .today, date: selectedDay?.date, color: settingVModel.selectedAccentColor, calendarNagivationPage: .week)
                        }
                    }
                    .padding(.horizontal)
                }
                
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear(perform: fetchData)
        .onChange(of: selectedDay) { _, _ in fetchData() }  // ✅ Reload when selectedDay changes
        .onChange(of: allActivities) { _, _ in fetchData() } // ✅ Reload when new items are added instantly
    }
    
    // MARK: - Fetch All Activity Types
    @MainActor
    private func fetchData() {
        guard let selectedDate = selectedDay?.date else {
            clearActivities()
            return
        }
        
        viewState = .loading
        let calendar = Calendar.current
        let weekdayString = "\(calendar.component(.weekday, from: selectedDate))"
        let selectedDayStart = calendar.startOfDay(for: selectedDate)
        
        // ✅ Filter reminders
        reminders = allActivities.filter {
            calendar.isDate($0.startDate, inSameDayAs: selectedDate) &&
            $0.isDeleted == false &&
            $0.taskType == .reminder
        }
        
        // ✅ Filter actual routines (ActivityTaskModel type == .routine)
        routines = allActivities.filter {
            $0.isDeleted == false &&
            $0.taskType == .routine &&
            calendar.isDate(calendar.startOfDay(for: $0.startDate), inSameDayAs: selectedDayStart)
        }
        
        // ✅ Filter spontaneous/regular activities
        regularActivities = allActivities.filter {
            $0.isDeleted == false &&
            $0.regular == true &&
            calendar.isDate($0.startDate, inSameDayAs: selectedDate)
        }
        .sorted { ($0.complationTime ?? .distantPast) < ($1.complationTime ?? .distantPast) }
        
        // ✅ Filter default routines: only show if valid and not already in scheduled list
        defaultRoutines = allDefaultRoutines.filter { routine in
            let start = calendar.startOfDay(for: routine.startDate)
            let end = calendar.startOfDay(for: routine.endDate ?? .distantFuture)
            let isInRange = selectedDayStart >= start && selectedDayStart <= end
            let matchesWeekday = routine.selectedDays.contains(weekdayString)
            return isInRange && matchesWeekday
        }
        .filter { defaultRoutine in
            !routines.contains(where: { $0.activityText == defaultRoutine.activityText })
        }
        
        // ✅ Set UI state
        viewState = (
            reminders.isEmpty &&
            routines.isEmpty &&
            regularActivities.isEmpty &&
            defaultRoutines.isEmpty
        ) ? .empty : .loaded
    }
    
    // MARK: - Reset View State
    private func clearActivities() {
        reminders = []
        routines = []
        regularActivities = []
        defaultRoutines = []
        viewState = .empty
    }

}

#Preview {
    // Create a mock in-memory model container
    let container = try! ModelContainer(
        for: ActivityTaskModel.self, EasyStride.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    // Create a mock EasyStride for the current day
    let mockDay = EasyStride(
        date: Date(),
        dayOfMonth: Calendar.current.component(.day, from: Date()),
        status: .neutral,
        dateMarked: Date()
    )
    // Create mock view models
    let settingVM = SettingViewModel()
    let mainVM = MainViewModel()
    let historyVM = HistoryViewModel(settingViewModel: SettingViewModel())
	WeeklyViewActivitySheet(
		settingVModel: settingVM,
		selectedDay: .constant(mockDay),
		categoryId: .constant(nil),
		modelContext: container.mainContext,
		weekStart: .monday,
		callback: {
		})
}

