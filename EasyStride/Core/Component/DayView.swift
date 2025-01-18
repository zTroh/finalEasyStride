import SwiftUI
import SwiftData

// MARK: - DayView
/// A view representing a day in the calendar, which can be displayed in different contexts such as the full month view or individual day view.
struct MonthlyDayView: View {
    var day: EasyStride // The day model representing the day's data
    @Binding var selectedDay: EasyStride?
    
    @State private var selected: Bool  = true
    @Query var activities: [ReminderDataModel]
    // MARK: - Body
    var body: some View {
        Button {
            /*
            selected.toggle()
            if (day.activities.isEmpty){
                if (activities.first(where:{ $0.startDate.formatMonthDayYear() == day.date.formatMonthDayYear()}) != nil){
                    selectedDay = day
                }else {
                    selectedDay = nil
                }
            } else {
                if selected {
                    selectedDay = nil
                } else {
                    selectedDay = day
                }
            }
            */
        } label: {
            dayContent
        }
    }
    var getRimColor:Color {
        if (activities.first(where:{ $0.startDate.formatMonthDayYear() == day.date.formatMonthDayYear()}) != nil){
            return Color.green
        } else {
            return Color.clear
        }
    }
}

// MARK: - Subviews and Computed Properties
extension MonthlyDayView {
    /// The content view for the day, showing the day number with appropriate styling.
    @ViewBuilder
    private var dayContent: some View {
        VStack(spacing: 20) {
        // Display the day number in a larger font for individual day view
        if selected && (day.status != nil && day.status != Status.none){
            background()
                .foregroundStyle(day.status?.color ?? Color.clear)
                .frame(height: 20)
        } else {
                ScalableTextView(bold: true, text: dayOfMonthText, baseFontSize: 20, sizeMultiplier: 1.0, maxFontSize: 25)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, minHeight: 5)
                    .foregroundStyle(day.isToday ? Color(AppConstants.Colors.appMain) : isDateOlderThanToday(day.date) ? .gray : day.isWeekend ? .red : .white )
                
            }
            Circle()
                .fill(getRimColor)
                .frame(width: 10, height: 10)
        }
    }
    /// Function to check if a date is older than the current date
        private func isDateOlderThanToday(_ date: Date) -> Bool {
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: Date()) // Current date without time components
            let inputDate = calendar.startOfDay(for: date) // Input date without time components
            return inputDate < today
    }
    
    /// Returns the day number as a string, or a space if the day number is nil.
    private var dayOfMonthText: String {
        day.dayOfMonth.map { "\($0)" } ?? " " // Return a single space to handle nil gracefully
    }
    
    private func background() -> some View {
        return ScalableImageView(imageName: day.status?.getStatusIconName ?? [AppConstants.IconNames.check, AppConstants.IconNames.xmark, AppConstants.IconNames.neutral].randomElement()!, baseSize: 40, sizeMultiplier: 1.0, maxSize: 40)
    }
}

// MARK: - DayView
/// A view representing a day in the calendar, which can be displayed in different contexts such as the full month view or individual day view.
struct WeekDayView: View {
    @State private var selected: Bool  = true
    var day: EasyStride // The day model representing the day's data
    var onDayTapped: () -> Void // Callback when a day is
    @Query var activities: [ReminderDataModel]
    // MARK: - Body
    var body: some View {

            Button {
                /*
                if day.activities.isEmpty {
                    selected.toggle()
                }
                onDayTapped()
                */
            } label: {
                VStack() {
                    dayOfWeekShort
                    createDayText()
                }
                .frame(maxWidth: .infinity)
            }
        }
    
    
    
    var getRimColor:Color {
        if (activities.first(where:{ $0.startDate.formatMonthDayYear() == day.date.formatMonthDayYear()}) != nil){
            return Color.purple
        } else {
            return Color.clear
        }
    }
}

// MARK: - Subviews and Computed Properties
extension WeekDayView {
    
    /// The content view for the day, showing the day number with appropriate styling.
    @ViewBuilder
    private func createDayText() -> some View {
        VStack {
            if selected && (day.status != nil && day.status != Status.none) {
                background()
                    .foregroundStyle(day.status?.color ?? Color.clear)
                    .frame(height: 120)
            } else {
                ScalableTextView(bold: true, text: "\(day.dayOfMonth ?? 0)", baseFontSize: 25, sizeMultiplier: 1.0, maxFontSize: 28)
                    .foregroundStyle(day.isToday ? .blue : day.isWeekend ? .red : .white)
                    .frame(maxWidth: .infinity,minHeight: 120)
            }
            Circle()
                .fill(getRimColor)
                .frame(width: 10, height: 10)
        }
    }
    /// The content view for the day, showing the day number with appropriate styling.
    private var dayOfWeekShort: some View {
        ScalableTextView(bold: true,text: day.dayOfWeekShort, baseFontSize: 20, sizeMultiplier: 1.0, maxFontSize: 21)
            .foregroundStyle(day.isWeekend ? .red : .white)
    }
    
    /// Returns the background color based on the day's status, or clear if no status is set.
    private func background() -> some View {
        return ScalableImageView(imageName: day.status?.getStatusIconName ?? "", baseSize: 120, sizeMultiplier: 1.0, maxSize: 120)
    }
}



