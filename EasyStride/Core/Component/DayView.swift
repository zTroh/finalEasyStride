import SwiftUI
import SwiftData

// MARK: - DayCacheManager
/// A singleton cache manager for optimizing activity and routine data fetching.
//final class DayCacheManager {
//    static let shared = DayCacheManager()
//    
//    private let activityCache = NSCache<NSString, NSArray>()
//    private let routineCache = NSCache<NSString, NSArray>()
//    
//    private init() {} // Prevent external instantiation
//    
//    /// Fetches and caches activities for a given date.
//    func fetchAndCacheActivities(for date: Date, context: ModelContext) -> [ActivityTaskModel] {
//        let key = cacheKey(for: date)
//        
//        if let cachedActivities = activityCache.object(forKey: key) as? [ActivityTaskModel] {
//            return cachedActivities
//        }
//        
//        let fetchDescriptor = FetchDescriptor<ActivityTaskModel>(predicate: ActivityTaskModel.returnReminders(date: date))
//        let activities = (try? context.fetch(fetchDescriptor)) ?? []
//        
//        activityCache.setObject(activities as NSArray, forKey: key)
//        return activities
//    }
//    
//    /// Fetches and caches routines for a given date.
//    func fetchAndCacheRoutines(for date: Date, context: ModelContext) -> [ActivityTaskModel] {
//        let key = cacheKey(for: date)
//        
//        if let cachedRoutines = routineCache.object(forKey: key) as? [ActivityTaskModel] {
//            return cachedRoutines
//        }
//        
//        let fetchDescriptor = FetchDescriptor<ActivityTaskModel>(predicate: ActivityTaskModel.returnRoutines(date: date))
//        let routines = (try? context.fetch(fetchDescriptor)) ?? []
//        
//        routineCache.setObject(routines as NSArray, forKey: key)
//        return routines
//    }
//    
//    /// Generates a unique cache key from a date.
//    private func cacheKey(for date: Date) -> NSString {
//        let formatter = DateFormatter()
//        formatter.dateFormat = "yyyy-MM-dd"
//        return NSString(string: formatter.string(from: date))
//    }
//}


// MARK: - MonthlyDayView
struct MonthlyDayView: View {
    var day: EasyStride
    @Binding var selectedDay: EasyStride?

    @Environment(\.modelContext) private var modelContext

    // **Use `@Query` to automatically update when new reminders/routines are added**
    @Query private var activities: [ActivityTaskModel]
    @Query private var routines: [ActivityTaskModel]
    @State private var selected: Bool  = true
    private let calendar = Calendar.current

    init(day: EasyStride, selectedDay: Binding<EasyStride?>) {
        self.day = day
        self._selectedDay = selectedDay

        // **Listen for changes in reminders & routines**
        self._activities = Query(filter: ActivityTaskModel.returnReminders(date: day.date))
        self._routines = Query(filter: ActivityTaskModel.returnRoutines(date: day.date))
    }

    var body: some View {
        Button {
            withAnimation {
                selected = !selected
                selectedDay = (selectedDay?.id == day.id) ? nil : day
            }
        } label: {
                dayContent
        }
    }
}

// MARK: - Computed Properties & Subviews
extension MonthlyDayView {
    private var dayContent: some View {
        VStack() { // ✅ Keeps spacing uniform
            if let dayNum = day.dayOfMonth { // ✅ Only show content for real days
                if selected && (day.status != nil && day.status != Status.none) {
                    background
                        .foregroundStyle(day.status?.color ?? .clear)
                        .frame(height: 30)
                } else {
                    ZStack {
                        if selectedDay == day {
                            RoundedRectangle(cornerRadius: AppConstants.Sizes.cornerRadius)
                                .foregroundColor(Color(AppConstants.Colors.appMain).opacity(0.2))
                        }
                        ScalableTextView(
                            bold: textBold,
                            text: "\(dayNum)",
                            baseFontSize: 20,
                            sizeMultiplier: 1.0,
                            maxFontSize: 25
                        )
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, minHeight: 30) // ✅ Ensures consistent height
                        .foregroundStyle(textColor)
                    }
                }

                // ✅ Capsules now always take up the same space
                Circle()
                    .fill(getCapsuleColor())
                    .frame(height: 10) // ✅ Keeps capsule size fixed
                    .padding(.horizontal, 6) // ✅ Ensures spacing consistency
            } else {
                // ✅ Empty day (placeholder) does NOT show anything, prevents misalignment
                Spacer().frame(height: 40) // ✅ Keeps blank cells aligned
            }
        }
    }

    // MARK: - Capsule Color Helper
    private func getCapsuleColor() -> LinearGradient {
        if hasBothEvents {
            return LinearGradient(
                colors: [AppConstants.Colors.routine, AppConstants.Colors.reminder],
                startPoint: .leading,
                endPoint: .trailing
            )
        } else if hasReminders {
            return LinearGradient(
                colors: [AppConstants.Colors.reminder, AppConstants.Colors.reminder],
                startPoint: .leading,
                endPoint: .trailing
            )
        } else if hasRoutines {
            return LinearGradient(
                colors: [AppConstants.Colors.routine, AppConstants.Colors.routine],
                startPoint: .leading,
                endPoint: .trailing
            )
        } else {
            return LinearGradient(
                colors: [.clear, .clear], // ✅ Transparent to maintain space
                startPoint: .leading,
                endPoint: .trailing
            )
        }
    }




    private var isSelected: Bool {
        selectedDay?.id == day.id
    }

    private var hasStatus: Bool {
        day.status != nil && day.status != Status.none
    }

    private var textColor: Color {
        if day.isToday {
            return Color(AppConstants.Colors.appMain)
        } else if isDateOlderThanToday && day.isWeekend {
            return .red
        } else if isDateOlderThanToday {
            return .gray
        } else if day.isWeekend {
            return .red
        }
        return .black
    }
    private var textBold: Bool {
        if day.isToday {
            return true
        }
        return false
    }

    /// ✅ Determines if **both reminders & routines exist**
    private var hasBothEvents: Bool {
        !activities.isEmpty && !routines.isEmpty
    }

    /// ✅ Determines if **only reminders exist**
    private var hasReminders: Bool {
        !activities.isEmpty && routines.isEmpty
    }

    /// ✅ Determines if **only routines exist**
    private var hasRoutines: Bool {
        activities.isEmpty && !routines.isEmpty
    }

    /// ✅ Fix: Ensure a valid icon is always returned
    private var background: some View {
        return ScalableImageView(imageName: day.status?.getStatusIconName ?? "", baseSize: 40, sizeMultiplier: 1.0, maxSize: 40)
    }


    private var isDateOlderThanToday: Bool {
        let today = calendar.startOfDay(for: Date())
        let inputDate = calendar.startOfDay(for: day.date)
        return inputDate < today
    }
}

// MARK: - WeekDayView
struct WeekDayView: View {
    var day: EasyStride
    @Binding var selectedDay: EasyStride?
    var onDayTapped: () -> Void

    @Query private var activities: [ActivityTaskModel]
    @Query private var routines: [ActivityTaskModel]
    @State private var selected: Bool  = true
    init(day: EasyStride, selectedDay: Binding<EasyStride?>, onDayTapped: @escaping () -> Void) {
        self.day = day
        self._selectedDay = selectedDay
        self.onDayTapped = onDayTapped
        self._activities = Query(filter: ActivityTaskModel.returnReminders(date: day.date))
        self._routines = Query(filter: ActivityTaskModel.returnRoutines(date: day.date))
    }

    var body: some View {
        Button {
            selected = !selected
            onDayTapped()
        } label: {
            ZStack {
                if selectedDay == day {
                    RoundedRectangle(cornerRadius: AppConstants.Sizes.cornerRadius)
                        .foregroundColor(Color(AppConstants.Colors.appMain).opacity(0.2))
                }
                VStack {
                    dayOfWeekShort
                    createDayText
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}

// MARK: - Computed Properties & Subviews
extension WeekDayView {
    private var dayOfWeekShort: some View {
        ScalableTextView(
            bold: true,
            text: day.dayOfWeekShort,
            baseFontSize: 20,
            sizeMultiplier: 1.0,
            maxFontSize: 21
        )
        .foregroundStyle(day.isWeekend ? .red : .black)
    }

    /// ✅ Show the **icon first** if available, then switch to the day number when clicked
    @ViewBuilder
    private var createDayText: some View {
        VStack {
            if selected && (day.status != nil && day.status != Status.none){
                background
                    .foregroundStyle(day.status?.color ?? .clear)
                    .frame(height: 120)
            } else {
                    ScalableTextView(
                        bold: true,
                        text: "\(day.dayOfMonth ?? 0)",
                        baseFontSize: 25,
                        sizeMultiplier: 1.0,
                        maxFontSize: 28
                    )
                    .foregroundStyle(day.isToday ? Color(AppConstants.Colors.appMain) : isDateOlderThanToday(day.date) ? .gray : day.isWeekend ? .red : .black )
                    .frame(maxWidth: .infinity, minHeight: 120)
                
            }
            // ✅ Show Different Colors for Events (Routines & Reminders)
            if hasBothEvents {
                Capsule().fill(LinearGradient(colors: [AppConstants.Colors.routine, AppConstants.Colors.reminder], startPoint: .leading, endPoint: .trailing)).frame(width: 50, height: 10) // Both
            } else if hasReminders {
                Capsule().fill(.purple).frame(width: 50, height: 10) // Reminders
            } else if hasRoutines {
                Capsule().fill(.green).frame(width: 50, height: 10) // Routines
            } else {
                Capsule().fill(.clear).frame(width: 50, height: 10) // Routines
            }
        }
    }
    /// Function to check if a date is older than the current date
        private func isDateOlderThanToday(_ date: Date) -> Bool {
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: Date()) // Current date without time components
            let inputDate = calendar.startOfDay(for: date) // Input date without time components
            return inputDate < today
    }

    /// ✅ Fix: Ensure a valid icon is always returned
    private var background: some View {
        return ScalableImageView(imageName: day.status?.getStatusIconName ?? "", baseSize: 120, sizeMultiplier: 1.0, maxSize: 120)
    }

    /// ✅ Determines if **both reminders & routines exist**
    private var hasBothEvents: Bool {
        !activities.isEmpty && !routines.isEmpty
    }

    /// ✅ Determines if **only reminders exist**
    private var hasReminders: Bool {
        !activities.isEmpty && routines.isEmpty
    }

    /// ✅ Determines if **only routines exist**
    private var hasRoutines: Bool {
        activities.isEmpty && !routines.isEmpty
    }
}
