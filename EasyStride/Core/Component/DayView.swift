import SwiftUI
import SwiftData

// MARK: - DayCacheManager
/// A singleton cache manager for optimizing activity and routine data fetching.
final class DayCacheManager {
    static let shared = DayCacheManager()
    
    private let activityCache = NSCache<NSString, NSArray>()
    private let routineCache = NSCache<NSString, NSArray>()
    
    private init() {} // Prevent external instantiation
    
    /// Fetches and caches activities for a given date.
    func fetchAndCacheActivities(for date: Date, context: ModelContext) -> [ActivityTaskModel] {
        let key = cacheKey(for: date)
        
        if let cachedActivities = activityCache.object(forKey: key) as? [ActivityTaskModel] {
            return cachedActivities
        }
        
        let fetchDescriptor = FetchDescriptor<ActivityTaskModel>(predicate: ActivityTaskModel.returnReminders(date: date))
        let activities = (try? context.fetch(fetchDescriptor)) ?? []
        
        activityCache.setObject(activities as NSArray, forKey: key)
        return activities
    }
    
    /// Fetches and caches routines for a given date.
    func fetchAndCacheRoutines(for date: Date, context: ModelContext) -> [ActivityTaskModel] {
        let key = cacheKey(for: date)
        
        if let cachedRoutines = routineCache.object(forKey: key) as? [ActivityTaskModel] {
            return cachedRoutines
        }
        
        let fetchDescriptor = FetchDescriptor<ActivityTaskModel>(predicate: ActivityTaskModel.returnRoutines(date: date))
        let routines = (try? context.fetch(fetchDescriptor)) ?? []
        
        routineCache.setObject(routines as NSArray, forKey: key)
        return routines
    }
    
    /// Generates a unique cache key from a date.
    private func cacheKey(for date: Date) -> NSString {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return NSString(string: formatter.string(from: date))
    }
}


// MARK: - MonthlyDayView
struct MonthlyDayView: View {
    var day: EasyStride
    @Binding var selectedDay: EasyStride?

    @Environment(\.modelContext) private var modelContext

    // **Use `@Query` to automatically update when new reminders/routines are added**
    @Query private var activities: [ActivityTaskModel]
    @Query private var routines: [ActivityTaskModel]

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
        VStack(spacing: 8) { // ✅ Keeps spacing uniform
            if let dayNum = day.dayOfMonth { // ✅ Only show content for real days
                if isSelected && hasStatus {
                    background
                        .foregroundStyle(day.status?.color ?? .clear)
                        .frame(height: 20)
                } else {
                    ScalableTextView(
                        bold: true,
                        text: "\(dayNum)",
                        baseFontSize: 20,
                        sizeMultiplier: 1.0,
                        maxFontSize: 25
                    )
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, minHeight: 30) // ✅ Ensures consistent height
                    .foregroundStyle(textColor)
                }

                // ✅ Show circles **only if this is a real day**
                if hasBothEvents {
                    Circle().fill(.blue).frame(width: 10, height: 10)
                } else if hasReminders {
                    Circle().fill(.purple).frame(width: 10, height: 10)
                } else if hasRoutines {
                    Circle().fill(.green).frame(width: 10, height: 10)
                } else {
                    Spacer().frame(height: 10) // ✅ Reserve height ONLY for real days
                }
            } else {
                // ✅ Empty day (placeholder) does NOT show anything, prevents misalignment
                Spacer().frame(height: 40) // ✅ Keeps blank cells aligned
            }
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
        } else if isDateOlderThanToday {
            return .gray
        } else if day.isWeekend {
            return .red
        }
        return .black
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

    private var background: some View {
        let defaultIcon = AppConstants.IconNames.check
        let iconName = day.status?.getStatusIconName.isEmpty == false ? day.status!.getStatusIconName : defaultIcon
        return ScalableImageView(
            imageName: iconName,
            baseSize: 40,
            sizeMultiplier: 1.0,
            maxSize: 40
        )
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

    @State private var showIcon: Bool // ✅ Track initial state based on if an icon exists

    init(day: EasyStride, selectedDay: Binding<EasyStride?>, onDayTapped: @escaping () -> Void) {
        self.day = day
        self._selectedDay = selectedDay
        self.onDayTapped = onDayTapped
        self._activities = Query(filter: ActivityTaskModel.returnReminders(date: day.date))
        self._routines = Query(filter: ActivityTaskModel.returnRoutines(date: day.date))
        
        // ✅ Default to showing the icon if a valid status icon exists
        self._showIcon = State(initialValue: !(day.status?.getStatusIconName.isEmpty ?? true))
    }

    var body: some View {
        Button {
            if hasStatusIcon {
                showIcon.toggle() // ✅ Only toggle if an icon exists
            }
            selectedDay = (selectedDay?.id == day.id) ? nil : day
            onDayTapped()
        } label: {
            VStack {
                dayOfWeekShort
                createDayText
            }
            .frame(maxWidth: .infinity)
        }
        .animation(.easeInOut, value: showIcon) // ✅ Smooth transition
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
            if showIcon, hasStatusIcon {
                background
                    .foregroundStyle(day.status?.color ?? .clear)
                    .frame(height: 60)
            } else {
                ScalableTextView(
                    bold: true,
                    text: "\(day.dayOfMonth ?? 0)",
                    baseFontSize: 25,
                    sizeMultiplier: 1.0,
                    maxFontSize: 28
                )
                .foregroundStyle(day.isToday ? .blue : day.isWeekend ? .red : .black)
                .frame(maxWidth: .infinity, minHeight: 60)
            }

            // ✅ Show Different Colors for Events (Routines & Reminders)
            if hasBothEvents {
                Circle().fill(.blue).frame(width: 10, height: 10) // Both
            } else if hasReminders {
                Circle().fill(.purple).frame(width: 10, height: 10) // Reminders
            } else if hasRoutines {
                Circle().fill(.green).frame(width: 10, height: 10) // Routines
            }
        }
    }

    /// ✅ Fix: Ensure a valid icon is always returned
    private var background: some View {
        let defaultIcon = "checkmark.circle.fill" // ✅ Fallback SF Symbol
    
        // ✅ Get the status icon name OR fallback if invalid
        let iconName = getValidSymbol(from: day.status?.getStatusIconName) ?? defaultIcon
    
        return Image(systemName: iconName) // ✅ Ensures SF Symbol is valid
            .resizable()
            .scaledToFit()
            .frame(width: 40, height: 40)
    }

    /// ✅ Returns `true` if there is a valid icon
    private var hasStatusIcon: Bool {
        guard let iconName = getValidSymbol(from: day.status?.getStatusIconName) else { return false }
        return !iconName.isEmpty
    }

    /// ✅ Helper Function: Ensures `getStatusIconName` is a valid SF Symbol
    private func getValidSymbol(from iconName: String?) -> String? {
        guard let icon = iconName, !icon.isEmpty else { return nil }
        
        // ✅ List of known valid SF Symbols
        let validSFIcons: Set<String> = [
            "checkmark.circle.fill", "xmark.circle.fill", "exclamationmark.circle.fill",
            "calendar.circle.fill", "star.circle.fill", "bell.circle.fill"
        ]
        
        return validSFIcons.contains(icon) ? icon : nil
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
