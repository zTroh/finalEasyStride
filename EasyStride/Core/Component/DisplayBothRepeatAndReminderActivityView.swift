
import SwiftUI
import SwiftData

// MARK: - DisplayBothRepeatAndReminderActivityView
/// A view to display repeated and reminder activities in a scrollable, draggable interface.
struct DisplayBothRepeatAndReminderActivityView: View {
    // MARK: - Properties
    var homeVModel: HomeViewModel
    @Query private var repeateds: [RoutineDataModel]
    @Query private var riminders: [ReminderDataModel]
    let currentDay: EasyStride?
    @Binding var dragOffset: CGSize
    @Binding var sidePosition: CGFloat
    @Binding var showingInspector: Bool
    @State private var isDragging = false
    @State private var isOffScreen: Bool = true // Determines if the view starts off-screen.

    // MARK: - Initializer
    init(
        homeVModel: HomeViewModel,
        currentDay: EasyStride?,
        sidePosition: Binding<CGFloat>,
        dragOffset: Binding<CGSize>,
        showingInspector: Binding<Bool>
    ) {
        self.homeVModel = homeVModel
        self.currentDay = currentDay
        self._sidePosition = sidePosition
        self._dragOffset = dragOffset
        self._showingInspector = showingInspector
        self._riminders = Query(filter: ReminderDataModel.currentPredicate())
    }

    // MARK: - Body
    var body: some View {
        ZStack {
            ScrollView {
                LazyVStack {
                    // Render Reminder Items
                    if !riminders.isEmpty {
                        ForEach(riminders) { item in
                            Reminder(
                                homeVModel: homeVModel,
                                reminder: item,
                                currentDay: currentDay,
                                showingInspector: $showingInspector
                            )
                        }
                    }
                    // Render Routine Items
                    if !filteredTasks.isEmpty {
                        ForEach(filteredTasks) { item in
                            Repeated(
                                homeVModel: homeVModel,
                                repeated: item,
                                currentDay: currentDay,
                                showingInspector: $showingInspector
                            )
                        }
                    }
                }
                .padding(.horizontal)
            }
            .offset(x: isOffScreen ? UIScreen.main.bounds.width : dragOffset.width + sidePosition)
            .gesture(dragGesture)
            .shadow(radius: isDragging ? 10 : 5)
            .onAppear(perform: evaluateOffScreenState)
            .onChange(of: repeateds.isEmpty || riminders.isEmpty) {
                withAnimation {
                    isOffScreen = repeateds.isEmpty && riminders.isEmpty
                }
            }
        }
    }

//    // MARK: - Computed Properties
//    /// Filters repeated tasks to match the current day of the week.
//    private var filteredTasks: [RoutineDataModel] {
//        let currentDayOfWeek = DayOfWeek.currentDayOfWeek()
//        return repeateds.filter { $0.forPredicate.contains(currentDayOfWeek) }
//    }
    // MARK: - Computed Properties
    /// Filters repeated tasks to match the current day of the week and checks if `isDeleted` is `false`.
    private var filteredTasks: [RoutineDataModel] {
        let currentDayOfWeek = DayOfWeek.currentDayOfWeek()
        return repeateds.filter {
            $0.forPredicate.contains(currentDayOfWeek) && !$0.isDeleted
        }
    }


    // MARK: - Gesture
    /// Handles drag gestures to update position.
    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { gesture in
                dragOffset = gesture.translation
                isDragging = true
            }
            .onEnded { _ in
                withAnimation(.spring()) {
                    if abs(dragOffset.width) > 150 {
                        sidePosition = dragOffset.width > 0
                            ? UIScreen.main.bounds.width
                            : -UIScreen.main.bounds.width
                    } else {
                        sidePosition = 0
                    }
                    dragOffset = .zero
                    isDragging = false
                }
            }
    }

    // MARK: - Helpers
    /// Evaluates if the view should start off-screen.
    private func evaluateOffScreenState() {
        isOffScreen = repeateds.isEmpty && riminders.isEmpty
    }

    /// Updates the off-screen state when data changes.
    private func updateOffScreenState(_: Bool) {
        withAnimation {
            isOffScreen = repeateds.isEmpty && riminders.isEmpty
        }
    }
}

// MARK: - Reminder View
fileprivate struct Reminder: View {
    var homeVModel: HomeViewModel
    let reminder: ReminderDataModel
    let currentDay: EasyStride?
    @Binding var showingInspector: Bool
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        HStack(spacing: 20) {
            // Status Indicator
            RoundedRectangle(cornerRadius: 10)
                .fill(.purple)
                .frame(width: 10)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white, lineWidth: 2))

            // Reminder Details
            VStack(alignment: .leading) {
                MainTextView(title: reminder.activities.name, color: getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray))
                    .lineLimit(2)
                    .strikethrough(reminder.status == .complete)
                    .padding(.bottom, AppConstants.Spacing.small)
                SubTextView(title: getMonthAndYear(from: reminder.date), color: getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray))
                SubTextView(title: getTime(from: reminder.time ?? Date()), color: getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray))
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Completion Checkbox
            CheckBoxIconView(iconName: reminder.status == .complete ? "checkmark.circle.fill" : "circle.fill")
                .colorMultiply(reminder.status == .complete ? .green : .white)
                .onTapGesture { toggleCompletion(for: reminder) }
        }
        .padding(10)
        .background(resolvedColor.opacity(0.2))
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        .overlay {
            RoundedRectangle(cornerRadius: AppConstants.Sizes.cornerRadius)
                .stroke( resolvedColor, lineWidth: 2)
                
        }
        .onTapGesture {
            homeVModel.selectedReminder = reminder
            showingInspector.toggle()
        }
    }

    // MARK: - Helpers
    private var resolvedColor: Color {
        Color(hex: reminder.colorHex) ?? .gray
    }

    private func toggleCompletion(for reminder: ReminderDataModel) {
        withAnimation {
            
            if reminder.status == .complete {
                let newItem = reminder
                newItem.status = .pending
            } else {
                let newItem = reminder
                newItem.status = .complete
                if currentDay != nil {
                    if currentDay?.status == Status.none {
                        currentDay?.status = Status.neutral
                    }
                }
                
            }
            
            if currentDay == nil {
                let currentDate = Date()
                let item = EasyStride(date: currentDate, dayOfMonth: Calendar.current.component(.day, from: currentDate), status: Status.neutral, dateMarked: currentDate)
                modelContext.insert(item)
            }

            saveContext()
        }
    }

    private func saveContext() {
        do {
            try modelContext.save()
            print("Context saved successfully!")
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
        }
    }
}

// MARK: - Repeated View
fileprivate struct Repeated: View {
    var homeVModel: HomeViewModel
    let repeated: RoutineDataModel
    let currentDay: EasyStride?
    @Binding var showingInspector: Bool
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        HStack {
            // Status Indicator
            RoundedRectangle(cornerRadius: 10)
                .fill(.green)
                .frame(width: 10)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white, lineWidth: 2))

            // Routine Details
            VStack(alignment: .leading) {
                MainTextView(title: repeated.title.name, color: getTextColor(for: Color(hex: repeated.colorHex) ?? Color.gray))
                    .lineLimit(2)
                    .strikethrough(repeated.status == .complete)
                    .padding(.bottom, AppConstants.Spacing.small)
                SubTextView(title: repeated.selectedDaysDescription, color: getTextColor(for: Color(hex: repeated.colorHex) ?? Color.gray))
                SubTextView(title: getTime(from: repeated.time ?? Date()), color: getTextColor(for: Color(hex: repeated.colorHex) ?? Color.gray))
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Completion Checkbox
            CheckBoxIconView(iconName: repeated.status == .complete ? "checkmark.circle.fill" : "circle.fill")
                .colorMultiply(repeated.status == .complete ? .green : .white)
                .overlay(Circle().stroke(Color.white, lineWidth: 2))
                .onTapGesture { toggleCompletion(for: repeated) }
        }
        .padding(10)
        .background(resolvedColor.opacity(0.2))
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        .overlay {
            RoundedRectangle(cornerRadius: AppConstants.Sizes.cornerRadius)
                .stroke( getTextColor(for: Color(hex: repeated.colorHex) ?? Color.gray), lineWidth: 2)
                .allowsHitTesting(false)
                
        }
        .onTapGesture {
            homeVModel.selectedRoutine = repeated
            showingInspector.toggle()
        }
    }

    // MARK: - Helpers
    private var resolvedColor: Color {
        Color(hex: repeated.colorHex) ?? .gray
    }
    /// Toggles the completion status of a repeated activity and updates the current day accordingly.
    /// - Parameter repeated: The `RoutineDataModel` representing the repeated activity.
    private func toggleCompletion(for repeated: RoutineDataModel) {
        withAnimation {
            // Toggle the status of the repeated activity
            let updatedStatus: ReminderStatus = repeated.status == .complete ? .pending : .complete
            updateStatus(for: repeated, to: updatedStatus)

            // Update the current day's activities
            updateCurrentDay(for: repeated)

            // Save the updated context
            saveContext()
        }
    }

    /// Updates the status of the given repeated activity.
    /// - Parameters:
    ///   - repeated: The `RoutineDataModel` to update.
    ///   - newStatus: The new `Status` to apply.
    private func updateStatus(for repeated: RoutineDataModel, to newStatus: ReminderStatus) {
        // Ensure the activity's status is updated safely
        repeated.status = newStatus
    }

    /// Updates the `currentDay` with the specified repeated activity.
    /// - Parameter repeated: The `RoutineDataModel` representing the repeated activity.
    private func updateCurrentDay(for repeated: RoutineDataModel) {
        // Ensure the current day exists
        if let currentDay = currentDay {
            // Handle case when the repeated activity is marked as pending
            if repeated.status == .pending {
                // Remove the activity from the current day's activities
                currentDay.activities.removeAll { $0.id == repeated.id }
            } else {
                // Add the activity to the current day's activities if marked as complete
                let activityEmoji = ActivityEmoji(id: repeated.id, name: repeated.title.name)
                if !currentDay.activities.contains(where: { $0.id == activityEmoji.id }) {
                    currentDay.activities.append(activityEmoji)
                }
                // Update the status of the current day if needed
                if currentDay.status == Status.none {
                    currentDay.status = .neutral
                }
            }
        } else {
            // Handle case when there is no `currentDay`
            createNewCurrentDay(with: repeated)
        }
    }

    /// Creates a new `EasyStride` instance for the current day with the given repeated activity.
    /// - Parameter repeated: The `RoutineDataModel` representing the repeated activity.
    private func createNewCurrentDay(with repeated: RoutineDataModel) {
        // Get the current date
        let currentDate = Date()

        // Create a new `EasyStride` instance
        let newDay = EasyStride(
            date: currentDate,
            dayOfMonth: Calendar.current.component(.day, from: currentDate),
            status: .neutral,
            dateMarked: currentDate
        )

        // Add the repeated activity as an `ActivityEmoji`
        let actionActivity = ActivityEmoji(id: repeated.id, name: repeated.title.name)
        newDay.activities.append(actionActivity)

        // Insert the new `EasyStride` into the model context
        modelContext.insert(newDay)
    }


    private func saveContext() {
        do {
            try modelContext.save()
            print("Context saved successfully!")
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
        }
    }
}

// MARK: - Extensions
private extension ReminderStatus {
    var statusIcon: String {
        self == .complete ? "checkmark.circle.fill" : "circle.fill"
    }
}

private extension RoutineDataModel {
    var selectedDaysDescription: String {
        selectedDays.map(\.rawValue).joined(separator: ",")
    }
}
#Preview {
    
}
