////
////  DisplayBothRepeatAndReminderActivityView.swift
////  EasyStride
////
////  Created by Dennis Lurlay on 10/22/24.
////
//import SwiftUI
//import SwiftData
//
//struct DisplayBothRepeatAndReminderActivityView: View {
//    var homeVModel: HomeViewModel
//    @Query private var repeateds: [RoutineDataModel]
//    @Query private var riminders: [ReminderDataModel]
//    let currentDay:EasyStride?
//    @Binding var dragOffset: CGSize
//    @Binding var sidePosition: CGFloat
//    @Binding  var showingInspector: Bool
//    @State private var isDragging = false
//    @State private var isOffScreen: Bool = true // Determines if the view starts off screen
////    let height: CGFloat
//
//    init(homeVModel: HomeViewModel,currentDay: EasyStride?, sidePosition:Binding<CGFloat>, dragOffset:Binding<CGSize>,showingInspector: Binding<Bool>) {
//        self.homeVModel = homeVModel
//        self._riminders = Query(filter: ReminderDataModel.currentPredicate())
//        self.currentDay = currentDay
//        self._sidePosition = sidePosition
//        self._dragOffset = dragOffset
//        self._showingInspector = showingInspector
//
////        self.height = height
//    }
//    var body: some View {
//        ZStack {
//            // Main Content that can be dragged
//            ScrollView( ) {
//                LazyVStack {
//                    if !riminders.isEmpty {
//                        ForEach(riminders) { item in
//                            ZStack {
//                                Reminder(homeVModel: homeVModel, reminder: item, currentDay: currentDay, showingInspector: $showingInspector)
//                            }
//                        }
//                    }
//                    if !filterTeasks.isEmpty {
//                        ForEach(filterTeasks) { item in
//                            ZStack {
//                                Repeated(homeVModel: homeVModel, repeated: item, currentDay: currentDay, showingInspector: $showingInspector)
//                            }
//                        }
//                    }
//                }
//            }
//            .padding(.horizontal)
//            .offset(x: isOffScreen ? UIScreen.main.bounds.width : dragOffset.width + sidePosition) // Start off-screen if arrays are empty
//            .gesture(
//                DragGesture()
//                    .onChanged { gesture in
//                        dragOffset = gesture.translation
//                        isDragging = true
//                    }
//                    .onEnded { gesture in
//                        withAnimation(.spring()) {
//                            let dragThreshold: CGFloat = 150
//                            
//                            if dragOffset.width > dragThreshold {
//                                // Move completely off-screen to the right
//                                sidePosition = UIScreen.main.bounds.width
//                            } else if dragOffset.width < -dragThreshold {
//                                // Move completely off-screen to the left
//                                sidePosition = -UIScreen.main.bounds.width
//                            } else {
//                                // If drag was small, snap back to the center
//                                sidePosition = 0
//                            }
//                            dragOffset = .zero
//                            isDragging = false
//                        }
//                    }
//            )
//            .shadow(radius: isDragging ? 10 : 5)
//            .onAppear {
//                // Start the view off-screen if both arrays are empty
//                if repeateds.isEmpty && riminders.isEmpty {
//                    isOffScreen = true
//                } else {
//                    isOffScreen = false
//                }
//            }.onChange(of: repeateds.isEmpty || riminders.isEmpty, { oldValue, newValue in
//                withAnimation {
//                    isOffScreen = newValue
//                }
//            })
//        }
//        
//    }
//    private var filterTeasks: [RoutineDataModel] {
//        let currentDayOfWeek = DayOfWeek.currentDayOfWeek()
//        return repeateds.filter({$0.forPredicate.contains(currentDayOfWeek)})
//    }
//
//}
//
//
//
//fileprivate struct Reminder: View {
//    
//    var homeVModel:HomeViewModel
//    @Environment(\.modelContext) private var modelContext
//    let reminder: ReminderDataModel
//    let currentDay: EasyStride?
//    @Binding  var showingInspector: Bool
//    var body: some View {
//        HStack(spacing: 20) {
//            RoundedRectangle(cornerRadius: 10)
//                .fill(.purple)
//                .frame(width: 10)
//                .overlay {
//                    RoundedRectangle(cornerRadius: 10)
//                        .stroke(Color.white, lineWidth: 2)
//                }
//            VStack(alignment: .leading) {
//                MainTextView(title: reminder.activities.name,color: getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray))
//                    .lineLimit(2)
//                    .strikethrough(reminder.status == .complete ? true : false)
//                SubTextView(title: getMonthAndYear(from: reminder.date),color: getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray))
//                SubTextView(title: getTime(from: reminder.time ?? Date()),color: getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray))
//            }
//            .frame(maxWidth: .infinity, alignment: .leading)
//            .onTapGesture {
//                homeVModel.selectedReminder = reminder
//                print(reminder)
//                showingInspector.toggle()
//            }
//            CheckBoxIconView(iconName:  reminder.status == .complete ? "checkmark.circle.fill" : "circle.fill")
//                    .colorMultiply(reminder.status == .complete ? getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray) : Color.gray)
//                    .onTapGesture {
//                        withAnimation {
//                            complate(reminder)
//                        }
//                    }
//        }
//        .padding(10)
//        .background(Color(hex: reminder.colorHex) ?? Color.gray)
//        .cornerRadius(AppConstants.Sizes.cornerRadius)
//    }
//    func complate(_ reminder: ReminderDataModel) {
//        if reminder.status == .complete {
//            let newItem = reminder
//            newItem.status = .pending
//        } else {
//            let newItem = reminder
//            newItem.status = .complete
//            
//        }
//        saveContext()
//    }
//    // Save the context after any changes
//    private func saveContext() {
//        do {
//            try modelContext.save()
//            print("Context saved successfully!")
//        } catch {
//            print("Failed to save context: \(error.localizedDescription)")
//        }
//    }
//}
//
//fileprivate struct Repeated: View {
//    var homeVModel: HomeViewModel //
//    @Environment(\.modelContext) private var modelContext
//    let repeated: RoutineDataModel
//    let currentDay: EasyStride?
//    @Binding  var showingInspector: Bool
//    var body: some View {
//        HStack() {
//            RoundedRectangle(cornerRadius: 10)
//                .fill(.green)
//                .frame(width: 10)
//                .overlay {
//                    RoundedRectangle(cornerRadius: 10)
//                        .stroke(Color.white, lineWidth: 2)
//                }
//                
//            VStack(alignment: .leading) {
//                MainTextView(title: repeated.title.name,color: getTextColor(for: Color(hex: repeated.colorHex) ?? Color.gray))
//                    .lineLimit(2)
//                    .strikethrough(repeated.status == .complete ? true : false)
//                SubTextView(title: repeated.selectedDays.map { $0.rawValue }.joined(separator: ", "),color: getTextColor(for: Color(hex: repeated.colorHex) ?? Color.gray))
//                SubTextView(title: getTime(from: repeated.time ?? Date()),color: getTextColor(for: Color(hex: repeated.colorHex) ?? Color.gray))
//            }
//            .frame(maxWidth: .infinity, alignment: .leading)
//            .onTapGesture {
//                homeVModel.selectedRoutine = repeated
//                showingInspector.toggle()
//            }
//            CheckBoxIconView(iconName:  repeated.status == .complete ? "checkmark.circle.fill" : "circle.fill")
//                .colorMultiply(repeated.status == .complete ? Color.green : Color.white)
//                .overlay{
//                    Circle()
//                        .stroke(Color.white, lineWidth: 2)
//                }
//                    .onTapGesture {
//                        withAnimation {
//                            complate(repeated)
//                            
//                        }
//                    }
//        }
//        .padding(10)
//        .background(Color(hex: repeated.colorHex) ?? Color.gray)
//        .cornerRadius(AppConstants.Sizes.cornerRadius)
//        
//    }
//    func complate(_ reminder: RoutineDataModel) {
//        
//        if reminder.status == .complete {
//            let newItem = reminder
//            newItem.status = .pending
//            if let currentDay = currentDay {
//                let newCurrentDay = currentDay
//                newCurrentDay.activities.removeAll(where: {$0.id == reminder.id})
//            } else {
//                let currentDate = Date()
//                let item = EasyStride(date: currentDate, dayOfMonth: Calendar.current.component(.day, from: currentDate), status: Status.neutral, dateMarked: currentDate)
//                let actionActivity = ActivityEmoji(id: newItem.id, name: newItem.title.name)
//                item.activities.append(actionActivity)
//            }
//           
//
//        } else {
//            let newItem = reminder
//            newItem.status = .complete
//            if let currentDay = currentDay {
//                let actionActivity = ActivityEmoji(id: newItem.id, name: newItem.title.name)
//                currentDay.activities.append(actionActivity)
//                print("found it complate not new")
//            }else {
//                let currentDate = Date()
//                let item = EasyStride(date: currentDate, dayOfMonth: Calendar.current.component(.day, from: currentDate), status: Status.neutral, dateMarked: currentDate)
//                let actionActivity = ActivityEmoji(id: newItem.id, name: newItem.title.name)
//                item.activities.append(actionActivity)
//                print("complate")
//            }
//        }
//        saveContext()
//    }
//    // Save the context after any changes
//    private func saveContext() {
//        do {
//            try modelContext.save()
//            print("Context saved successfully!")
//        } catch {
//            print("Failed to save context: \(error.localizedDescription)")
//        }
//    }
//}
//
////#Preview {
////    DisplayBothRepeatAndReminderActivityView()
////}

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

    // MARK: - Computed Properties
    /// Filters repeated tasks to match the current day of the week.
    private var filteredTasks: [RoutineDataModel] {
        let currentDayOfWeek = DayOfWeek.currentDayOfWeek()
        return repeateds.filter { $0.forPredicate.contains(currentDayOfWeek) }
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
                SubTextView(title: getMonthAndYear(from: reminder.date), color: getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray))
                SubTextView(title: getTime(from: reminder.time ?? Date()), color: getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .onTapGesture {
                homeVModel.selectedReminder = reminder
                showingInspector.toggle()
            }

            // Completion Checkbox
            CheckBoxIconView(iconName: reminder.status == .complete ? "checkmark.circle.fill" : "circle.fill")
                .colorMultiply(reminder.status == .complete ? .green : .white)
                .onTapGesture { toggleCompletion(for: reminder) }
        }
        .padding(10)
        .background(resolvedColor)
        .cornerRadius(AppConstants.Sizes.cornerRadius)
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
                print("nil")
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
                SubTextView(title: repeated.selectedDaysDescription, color: getTextColor(for: Color(hex: repeated.colorHex) ?? Color.gray))
                SubTextView(title: getTime(from: repeated.time ?? Date()), color: getTextColor(for: Color(hex: repeated.colorHex) ?? Color.gray))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .onTapGesture {
                homeVModel.selectedRoutine = repeated
                showingInspector.toggle()
            }

            // Completion Checkbox
            CheckBoxIconView(iconName: repeated.status == .complete ? "checkmark.circle.fill" : "circle.fill")
                .colorMultiply(repeated.status == .complete ? .green : .white)
                .overlay(Circle().stroke(Color.white, lineWidth: 2))
                .onTapGesture { toggleCompletion(for: repeated) }
        }
        .padding(10)
        .background(resolvedColor)
        .cornerRadius(AppConstants.Sizes.cornerRadius)
    }

    // MARK: - Helpers
    private var resolvedColor: Color {
        Color(hex: repeated.colorHex) ?? .gray
    }

    private func toggleCompletion(for repeated: RoutineDataModel) {
        withAnimation {
            if repeated.status == .complete {
                let newItem = repeated
                newItem.status = .pending
            }else {
                let newItem = repeated
                newItem.status = .complete
            }
            updateCurrentDay(for: repeated)
            saveContext()
        }
    }

    private func updateCurrentDay(for repeated: RoutineDataModel) {
        if let currentDay = currentDay {
            if repeated.status == .pending {
                currentDay.activities.removeAll { $0.id == repeated.id }
            } else {
                currentDay.activities.append(ActivityEmoji(id: repeated.id, name: repeated.title.name))
                if currentDay.status == Status.none {
                    currentDay.status = Status.neutral
                }
            }
        } else {
            let newItem = repeated
            let currentDate = Date()
            let item = EasyStride(date: currentDate, dayOfMonth: Calendar.current.component(.day, from: currentDate), status: Status.neutral, dateMarked: currentDate)
            let actionActivity = ActivityEmoji(id: newItem.id, name: newItem.title.name)
            item.activities.append(actionActivity)
            modelContext.insert(item)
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
