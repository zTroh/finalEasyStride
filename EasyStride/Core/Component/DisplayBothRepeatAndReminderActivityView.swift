//
//  DisplayBothRepeatAndReminderActivityView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/22/24.
//
import SwiftUI
import SwiftData

struct DisplayBothRepeatAndReminderActivityView: View {
    @Query private var repeateds: [RoutineDataModel]
    @Query private var riminders: [ReminderDataModel]
    let currentDay:EasyStride?
    @Binding var dragOffset: CGSize
    @Binding var sidePosition: CGFloat
    @Binding  var showingInspector: Bool
    @State private var isDragging = false
    @State private var isOffScreen: Bool = true // Determines if the view starts off screen
//    let height: CGFloat

    init(currentDay: EasyStride?, sidePosition:Binding<CGFloat>, dragOffset:Binding<CGSize>,showingInspector: Binding<Bool>) {
        
        self._riminders = Query(filter: ReminderDataModel.currentPredicate())
        self.currentDay = currentDay
        self._sidePosition = sidePosition
        self._dragOffset = dragOffset
        self._showingInspector = showingInspector

//        self.height = height
    }
    var body: some View {
        ZStack {
            // Main Content that can be dragged
            List {
                VStack {
                    if !riminders.isEmpty {
                        ForEach(riminders) { item in
                            ZStack {
                                Reminder(reminder: item, currentDay: currentDay, showingInspector: $showingInspector)
                            }
                        }
                    }
                    if !repeateds.isEmpty {
                        ForEach(filterTeasks) { item in
                            ZStack {
                                Repeated(repeated: item, currentDay: currentDay, showingInspector: $showingInspector)
                            }
                        }
                    }
                }
                .listRowBackground(Color.clear)
            }
            .listStyle(.grouped)
            .scrollContentBackground(.hidden)
            .listRowSeparator(.hidden)
            .offset(x: isOffScreen ? UIScreen.main.bounds.width : dragOffset.width + sidePosition) // Start off-screen if arrays are empty
            .gesture(
                DragGesture()
                    .onChanged { gesture in
                        dragOffset = gesture.translation
                        isDragging = true
                    }
                    .onEnded { gesture in
                        withAnimation(.spring()) {
                            let dragThreshold: CGFloat = 150
                            
                            if dragOffset.width > dragThreshold {
                                // Move completely off-screen to the right
                                sidePosition = UIScreen.main.bounds.width
                            } else if dragOffset.width < -dragThreshold {
                                // Move completely off-screen to the left
                                sidePosition = -UIScreen.main.bounds.width
                            } else {
                                // If drag was small, snap back to the center
                                sidePosition = 0
                            }
                            dragOffset = .zero
                            isDragging = false
                        }
                    }
            )
            .shadow(radius: isDragging ? 10 : 5)
            .onAppear {
                // Start the view off-screen if both arrays are empty
                if repeateds.isEmpty && riminders.isEmpty {
                    isOffScreen = true
                } else {
                    isOffScreen = false
                }
            }.onChange(of: repeateds.isEmpty || riminders.isEmpty, { oldValue, newValue in
                withAnimation {
                    isOffScreen = newValue
                }
            })
        }
        
    }
    private var filterTeasks: [RoutineDataModel] {
        let currentDayOfWeek = DayOfWeek.currentDayOfWeek()
        return repeateds.filter({$0.forPredicate.contains(currentDayOfWeek)})
    }

}



fileprivate struct Reminder: View {
    
    @State private var homeVModel = HomeViewModel() //
    @Environment(\.modelContext) private var modelContext
    let reminder: ReminderDataModel
    let currentDay: EasyStride?
    @Binding  var showingInspector: Bool
    var body: some View {
        HStack(spacing: 20) {
            RoundedRectangle(cornerRadius: 10)
                .fill(.purple)
                .frame(width: 10)
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.white, lineWidth: 2)
                }
            VStack(alignment: .leading) {
                MainTextView(title: reminder.activities.name,color: getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray))
                    .lineLimit(2)
                    .strikethrough(reminder.status == .complete ? true : false)
                SubTextView(title: getMonthAndYear(from: reminder.date),color: getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray))
                SubTextView(title: getTime(from: reminder.time ?? Date()),color: getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .onTapGesture {
                homeVModel.selectedReminder = reminder
                showingInspector.toggle()
            }
            CheckBoxIconView(iconName:  reminder.status == .complete ? "checkmark.circle.fill" : "circle.fill")
                    .colorMultiply(reminder.status == .complete ? getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray) : Color.gray)
                    .onTapGesture {
                        withAnimation {
                            complate(reminder)
                        }
                    }
        }
        .padding(10)
        .background(Color(hex: reminder.colorHex) ?? Color.gray)
        .cornerRadius(AppConstants.Sizes.cornerRadius)
    }
    func complate(_ reminder: ReminderDataModel) {
        if reminder.status == .complete {
            let newItem = reminder
            newItem.status = .pending
        } else {
            let newItem = reminder
            newItem.status = .complete
            
        }
        saveContext()
    }
    // Save the context after any changes
    private func saveContext() {
        do {
            try modelContext.save()
            print("Context saved successfully!")
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
        }
    }
}

fileprivate struct Repeated: View {
    @State private var homeVModel = HomeViewModel() //
    @Environment(\.modelContext) private var modelContext
    let repeated: RoutineDataModel
    let currentDay: EasyStride?
    @Binding  var showingInspector: Bool
    var body: some View {
        HStack() {
            RoundedRectangle(cornerRadius: 10)
                .fill(.green)
                .frame(width: 10)
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.white, lineWidth: 2)
                }
                
            VStack(alignment: .leading) {
                MainTextView(title: repeated.title.name,color: getTextColor(for: Color(hex: repeated.colorHex) ?? Color.gray))
                    .lineLimit(2)
                    .strikethrough(repeated.status == .complete ? true : false)
                SubTextView(title: repeated.selectedDays.map { $0.rawValue }.joined(separator: ", "),color: getTextColor(for: Color(hex: repeated.colorHex) ?? Color.gray))
                SubTextView(title: getTime(from: repeated.time ?? Date()),color: getTextColor(for: Color(hex: repeated.colorHex) ?? Color.gray))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .onTapGesture {
                
                homeVModel.selectedRoutine = repeated
                showingInspector.toggle()
            }
            CheckBoxIconView(iconName:  repeated.status == .complete ? "checkmark.circle.fill" : "circle.fill")
                .colorMultiply(repeated.status == .complete ? Color.green : Color.white)
                .overlay{
                    Circle()
                        .stroke(Color.white, lineWidth: 2)
                }
                    .onTapGesture {
                        withAnimation {
                            complate(repeated)
                            
                        }
                    }
        }
        .padding(10)
        .background(Color(hex: repeated.colorHex) ?? Color.gray)
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        
    }
    func complate(_ reminder: RoutineDataModel) {
        
        if reminder.status == .complete {
            let newItem = reminder
            newItem.status = .pending
            if let currentDay = currentDay {
                let newCurrentDay = currentDay
                newCurrentDay.activities.removeAll(where: {$0.id == reminder.id})
            } else {
                let currentDate = Date()
                let item = EasyStride(date: currentDate, dayOfMonth: Calendar.current.component(.day, from: currentDate), status: Status.neutral, dateMarked: currentDate)
                let actionActivity = ActivityEmoji(id: newItem.id, name: newItem.title.name)
                item.activities.append(actionActivity)
            }
           

        } else {
            let newItem = reminder
            newItem.status = .complete
            if let currentDay = currentDay {
                let actionActivity = ActivityEmoji(id: newItem.id, name: newItem.title.name)
                currentDay.activities.append(actionActivity)
                print("found it complate not new")
            }else {
                let currentDate = Date()
                let item = EasyStride(date: currentDate, dayOfMonth: Calendar.current.component(.day, from: currentDate), status: Status.neutral, dateMarked: currentDate)
                let actionActivity = ActivityEmoji(id: newItem.id, name: newItem.title.name)
                item.activities.append(actionActivity)
                print("complate")
            }
        }
        saveContext()
    }
    // Save the context after any changes
    private func saveContext() {
        do {
            try modelContext.save()
            print("Context saved successfully!")
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
        }
    }
}

//#Preview {
//    DisplayBothRepeatAndReminderActivityView()
//}
