//
//  CreateReminderView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

import SwiftData
import SwiftUI

//enum LayoutOption: String, Codable, CaseIterable {
//    case list = "List"
//    case grid = "Grid"
//    
//    var icon: String {
//        switch self {
//        case .list: return "list.dash"
//        case .grid: return "square.grid.3x2"
//        }
//    }
//}


//struct CreateReminderView: View {
//    @State private var vModel = CreateReminderViewModel()
//    @Query(filter: #Predicate<RoutineDataModel>{ item in item.isEmoji == true}) var routineEmoji: [RoutineDataModel]
//    @Query(filter: #Predicate<RoutineDataModel>{ item in item.isEmoji == false}) var routineString: [RoutineDataModel]
//    @Query(filter: #Predicate<ReminderDataModel>{ item in item.isEmoji == true}) var reminderEmoji: [ReminderDataModel]
//    @Query(filter: #Predicate<ReminderDataModel>{ item in item.isEmoji == false}) var reminderString: [ReminderDataModel]
//    @Query(filter: EasyStride.currentPredicate()) var currentDay:[EasyStride]
//    @State private var selectedView: LayoutOption = .list
//    
//    
//    @Environment(\.modelContext) private var modelContext
//    @Binding var dismiss: Bool
//    @State private var alertOptions: [AlertTime] = AlertTime.allCases
//    @State private var selectedAlert: AlertTime = .none
//    @State var createNewActivity: Bool = true
//    @State var showSingleScreen: Bool = true
//    private let gridItem:[GridItem] = Array(repeating: GridItem(.flexible()), count: 3)
//    
//    var body: some View {
//        NavigationView {
////            VStack {
////            if showSingleScreen{
////                KeyboardResponsiveView{
////                    ZStack(alignment: .bottom) {
////                        VStack {
////                            List {
////                                
////                                if let currenDay = currentDay.first{
////                                    if !currenDay.activitiesEmoji.isEmpty || !currenDay.activities.isEmpty {
////                                        Section {
////                                            ForEach(currenDay.activities, id: \.self) { item in
////                                                Text(item.name)
////                                                    .frame(maxWidth: .infinity, alignment: .leading)
////                                                    .padding()
////                                                    .cornerRadius(8)
////                                                    .onTapGesture {
////                                                        vModel.isEditing = true
////                                                        vModel.editeCurrentDayActivity = item
////                                                        vModel.title = item.name
////                                                        vModel.color = Color(hex: item.colorHex) ?? Color.gray
////                                                        vModel.typeOfActivity = .activity
////                                                    }
////                                                
////                                            }
////                                            .onDelete(perform: deleteActivity)
////                                            .listRowBackground(Color.clear)
////                                            ListItem(vModel: vModel, currentDay: currenDay)
////                                            
////                                        } header: {
////                                            Text("Today Activities")
////                                        }
////                                    }
////                                    
////                                }
////                                
////                                
////                                Section {
////                                    ForEach(reminderString){ reminder in
////                                        reminderRowView(reminder)
////                                            .swipeActions {
////                                                
////                                                Button {
////                                                    
////                                                } label: {
////                                                    HeaderIconView(iconName: AppConstants.IconNames.trashCan)
////                                                }
////                                                .tint(.red)
////                                                Button {
////                                                    
////                                                } label: {
////                                                    HeaderIconView(iconName: AppConstants.IconNames.edit)
////                                                }
////                                                .tint(.green)
////                                            }
////                                    }
////                                    //                                .onDelete(perform: deleteReminder)
////                                    //                                RiminderEmoji()
////                                    LazyVGrid(columns: gridItem, spacing:  AppConstants.Spacing.medium) {
////                                        ForEach(reminderEmoji) { activity in
////                                            AddActivityCellView(activity: activity.activities, activeDelete: false, smallImage: false, clear: false)
////                                                .onTapGesture(count: 2) {
////                                                    deleteActivity(activity: activity)
////                                                }
////                                        }
////                                        
////                                    }
////                                    .listRowBackground(Color.clear)
////                                } header: {
////                                    Text("Reminder Activities")
////                                }
////                                .listRowBackground(Color.clear)
////                                
////                                Section {
////                                    //                                RoutineEmoji()
////                                    LazyVGrid(columns: gridItem, spacing:  AppConstants.Spacing.medium) {
////                                        ForEach(routineEmoji) { activity in
////                                            AddActivityCellView(activity: activity.title, activeDelete: false, smallImage: false, clear: false)
////                                                .onTapGesture(count: 2) {
////                                                    deleteActivity(activity: activity)
////                                                }
////                                        }
////                                        
////                                        
////                                    }
////                                    .listRowBackground(Color.clear)
////                                    ForEach(routineString) { activity in
////                                        VStack(alignment: .leading) {
////                                            MainTextView(
////                                                title: activity.title.name)
////                                            SubTextView(
////                                                title: activity.selectedDays.map
////                                                { $0.rawValue }.joined(
////                                                    separator: ", "))
////                                            SubTextView(
////                                                title: activity.time.map {
////                                                    timeFormatter.string(
////                                                        from: $0)
////                                                }
////                                                ?? timeFormatter.string(
////                                                    from: Date()))
////                                        }
////                                        .swipeActions(content: {
////                                            Button {
////                                                
////                                            } label: {
////                                                HeaderIconView(iconName: AppConstants.IconNames.trashCan)
////                                            }
////                                            .tint(.red)
////                                            Button {
////                                                
////                                            } label: {
////                                                HeaderIconView(iconName: AppConstants.IconNames.edit)
////                                            }
////                                            .tint(.green)
////                                        })
////                                                  
////                                        .listRowBackground(Color.clear)
////                                    }
////                                    .onDelete(perform: deleteRoutine)
////                                } header: {
////                                    Text("Routine Activities")
////                                }
////                                
////                                
////                                
////                            }
////                            .listStyle(.grouped)
////                            .inspector(isPresented: $createNewActivity) {
////                                reminderInputView()
////                                    .presentationDetents([.medium, .large])
////                            }
////                            
////                            //                        if createNewActivity {
////                            //                            reminderInputView()
////                            //                        }
////                        }
////                        .alert(isPresented: $vModel.showAlert) {
////                            Alert(
////                                title: Text("Edit Restricted"),
////                                message: Text(
////                                    "You cannot edit a reminder that is older than the current date."
////                                ),
////                                dismissButton: .default(Text("OK"))
////                            )
////                        }
////                    }
////                }
////            }else {
////                SectionTaskView()
////            }
////        }
//            
////            .ignoresSafeArea(edges: .bottom)
////                .toolbar {
////                    //                        ToolbarItem(placement: .principal) {
////                    //                            ScalableTextView(bold: true, text: "Add Activity", baseFontSize: 20, sizeMultiplier: 1.3, maxFontSize: 35)
////                    //                        }
////                    ToolbarItem(placement: .cancellationAction) {
////                        //                ExiteButton(dismiss: $dismiss, keysDismiss: $isFirstResponder)
////                        ExiteButton(dismiss: $dismiss)
////                    }
////                    ToolbarItem(placement: .topBarTrailing) {
////                        HStack {
////                            if showSingleScreen {
////                                AddButton(createNewActivity: $createNewActivity)
////                            }
////                            if !createNewActivity {
////                                Button{
////                                    withAnimation {
////                                        showSingleScreen.toggle()
////                                    }
////                                } label: {
////                                    HeaderIconView(iconName:showSingleScreen ? "square.grid.2x2.fill" :  "square.stack")
////                                }
////                            }
////                            
////                        }
////                    }
////                }
////
////            .navigationTitle("Activities")
////            .navigationBarTitleDisplayMode(.inline)
//            
//        }
//    }
//    // MARK: - Function 2: Delete an ActivityEmoji for a given key with status check
//    func deleteActivity( activity: RoutineDataModel) {
//        modelContext.delete(activity)
//        saveContext()
//    }
//    // MARK: - Function 2: Delete an ActivityEmoji for a given key with status check
//    func deleteActivity( activity: ReminderDataModel) {
//        modelContext.delete(activity)
//        saveContext()
//        
//    }
//    // Delete current activity and save for redo
//    func deleteActivity(at indexSet: IndexSet) {
//        guard let index = indexSet.first else { return }
//        guard let day = currentDay.first else { return }
//        vModel.title = ""
//        vModel.isEditing = false
//        vModel.editingCurrentDayActivityIndex = index
//        vModel.editeCurrentDayActivity = day.activities[index]
//        vModel.deleteCurrentDayActivity = true
//        vModel.showRedoButtonForLimitedTime()
//        
//        
//        
//        day.activities.remove(at: index)
//        saveContext()
//        
//        
//    }
//    
//    func complate(_ reminder: ReminderDataModel) {
//        if reminder.status == .complete {
//            let newItem = reminder
//            newItem.status = .pending
//        } else {
//            let newItem = reminder
//            newItem.status = .complete
//        }
//        saveContext()
//    }
//    // Helper function for displaying a reminder row
//    private func reminderRowView(_ reminder: ReminderDataModel) -> some View {
//        HStack(spacing: 20) {
//            CheckBoxIconView(
//                iconName: reminder.status == .complete
//                ? "checkmark.square.fill" : "square.fill"
//            )
//            .colorMultiply(
//                reminder.status == .complete
//                ? getTextColor(
//                    for: Color(hex: reminder.colorHex) ?? Color.gray)
//                : Color.gray
//            )
//            .onTapGesture {
//                withAnimation {
//                    complate(reminder)
//                }
//            }
//            
//            VStack(alignment: .leading) {
//                MainTextView(
//                    title: reminder.activities.name)
//                .strikethrough(reminder.status == .complete ? true : false)
//                SubTextView(
//                    title: getMonthAndYear(from: reminder.date))
//                SubTextView(
//                    title: getTime(from: reminder.time ?? Date()))
//                //            SubTextView(title: reminder.status.rawValue.capitalized)
//                
//            }
//            .frame(maxWidth: .infinity, alignment: .leading)
//            .onTapGesture {
//                if let index = reminderString.firstIndex(where: {
//                    $0.id == reminder.id
//                }) {
//                    vModel.typeOfActivity = .remind
//                    startEditingReminder(at: index)
//                }
//            }
//            
//        }
//        
//        
//    }
//    
//    // Helper function for input view
////    private func reminderInputView() -> some View {
////        GroupBox {
////         
////            if vModel.typeOfActivity == .routine {
////                SelectDaysOfTheWeekView(selectedDays: $vModel.selectedDays)
////            }
////            SelectActivityView(vModel: vModel, title: $vModel.title, emoji: $vModel.emoji)
////            Divider()
////            SelectTimeView(startDate: $vModel.selectedTime)
////            if vModel.typeOfActivity == .remind {
////                SelectDateView(selectedDate: $vModel.selectedDate)
////            }
////            Divider()
////            HStack {
////                ColorPicker(selection: $vModel.color) {
////                    MidStringView(title: "Color")
////                }
////                SelectColorView(color: $vModel.color)
////            }
////            Divider()
////            Picker("month view", selection: $vModel.typeOfActivity) {
////                ForEach(ActivityType.allCases, id:\.rawValue){ type in
////                    MidStringView(title: type.rawValue)
////                        .tag(type)
////                }
////            }
////            .pickerStyle(.segmented)
////            Button {
////                switch vModel.typeOfActivity {
////                case .activity:
////                    addCurrentDayActivity()
////                case .remind:
////                    addOrUpdateReminder()
////                case .routine:
////                    addOrUpdateReActivity()
////                }
////                vModel.isEditing = false
////            } label: {
////                HStack {
////                    SettingSectionIconView(iconName: "square.and.arrow.down")
////                    MidStringView(
////                        title: vModel.isEditing ? "Update" : "Add")
////                }
////                .frame(maxWidth: .infinity)
////            }
////            .customButtonStyle(color: nil, backGroundColor: activeButton() ? Color.gray : Color.green)
////            .disabled(activeButton())
////            .safeAreaPadding(.bottom)
////        }
////    }
//    func activeButton() -> Bool {
//        switch vModel.typeOfActivity {
//        case .activity:
//            return  false
//        case .remind:
//            return (vModel.title.isEmpty && Date.now == vModel.selectedTime) ? true : false
//        case .routine:
//            return vModel.selectedDays.isEmpty ? true : false
//        }
//    }
//    // Add new or update existing activity
////    func addOrUpdateReActivity() {
////        if vModel.isEditing {
////            if vModel.title.isEmpty {
////                vModel.editedRoutine?.title = ActivityEmoji(name: vModel.emoji)
////                vModel.editedRoutine?.time = vModel.selectedTime
////                vModel.editedRoutine?.selectedDays = Array(vModel.selectedDays)
////                vModel.editedRoutine?.forPredicate = vModel.selectedDays.map({$0.rawValue})
////                vModel.editedRoutine?.colorHex = vModel.color.toHex() ?? "#FFFFFF"
////                vModel.editedRoutine?.isEmoji = true
////                
////            } else {
////                vModel.editedRoutine?.title = ActivityEmoji(name: vModel.title)
////                vModel.editedRoutine?.time = vModel.selectedTime
////                vModel.editedRoutine?.selectedDays = Array(vModel.selectedDays)
////                vModel.editedRoutine?.forPredicate = vModel.selectedDays.map({$0.rawValue})
////                vModel.editedRoutine?.colorHex = vModel.color.toHex() ?? "#FFFFFF"
////                vModel.editedRoutine?.isEmoji = false
////                
////            }
////            vModel.isEditing = false
////            vModel.selectedTime =  Date()
////            vModel.selectedDate =  Date()
////            vModel.selectedStatus = .pending
////            vModel.color = Color.clear
////            vModel.title = ""
////        } else {
////            if vModel.title.isEmpty {
////                let newActivity = RoutineDataModel(
////                    id: UUID(), date: Date(), time: vModel.selectedTime,
////                    status: .pending, title: ActivityEmoji(name: vModel.emoji),
////                    selectedDays: Array(vModel.selectedDays), forPredicate: vModel.selectedDays.map({$0.rawValue}),
////                    colorHex: vModel.color.toHex() ?? "#FFFFFF", isEmoji: true)
////                modelContext.insert(newActivity)
////            } else {
////                let newActivity = RoutineDataModel(
////                    id: UUID(), date: Date(), time: vModel.selectedTime,
////                    status: .pending, title: ActivityEmoji(name: vModel.title),
////                    selectedDays: Array(vModel.selectedDays),forPredicate: vModel.selectedDays.map({$0.rawValue}),
////                    colorHex: vModel.color.toHex() ?? "#FFFFFF",
////                    isEmoji: false)
////                modelContext.insert(newActivity)
////            }
////            vModel.title = ""
////        }
////        saveContext()
////    }
//    // Start editing a reminder
//    func startEditingReminder(at index: Int) {
//        let reminder = reminderString[index]
//        
//        // Get current date without time
//        let today = Calendar.current.startOfDay(for: Date())
//        let reminderDate = Calendar.current.startOfDay(for: reminder.date)
//        
//        // Restrict editing if the reminder date is strictly before today and restriction is enabled
//        if vModel.restrictEditingForPastDates && reminderDate < today {
//            vModel.showAlert = true
//            return
//        }
//        
//        // Set the ViewModel to edit the reminder
//        vModel.title = reminder.activities.name
//        vModel.selectedDate = reminder.date
//        vModel.selectedTime = reminder.time ?? Date()
//        vModel.selectedStatus = reminder.status
//        vModel.editingReminderIndex = index
//        vModel.isEditing = true
//        vModel.editedReminder = reminderString[index]
//        //        vModel.showRedoButton = false
//    }
//    // Start editing an activity
////    func startEditingReActivity(at activity: RoutineDataModel) {
////        vModel.title = activity.title.name
////        vModel.selectedDays = Set(activity.selectedDays)
////        vModel.selectedTime = activity.time ?? Date()
////        vModel.color = Color(hex: activity.colorHex) ?? Color.gray
////        vModel.editingRoutineIndex = routineString.firstIndex(where: {
////            $0.id == activity.id
////        })
////        vModel.editedRoutine = activity
////        vModel.isEditing = true
////        vModel.typeOfActivity = .routine
////        //        vModel.showRedoButton = false
////    }
//    
//    // Delete activity and save for redo
//    func deleteReActivity(activity: RoutineDataModel) {
//        modelContext.delete(activity)
//        saveContext()
//        vModel.editedRoutine = activity
//        vModel.deleteRoutine = true
//        vModel.showRedoButtonForLimitedTime()
//        
//    }
//    // Delete reminder and save for redo
//    func deleteReminder(at offsets: IndexSet) {
//        if let index = offsets.first {
//            let newItem = reminderString[index]
//            modelContext.delete(newItem)
//            saveContext()
//            vModel.editedReminder = newItem
//            vModel.editingReminderIndex = index
//            vModel.deleteReminder = true
//            vModel.showRedoButtonForLimitedTime()
//        }
//    }
//    // Delete reminder and save for redo
//    func deleteRoutine(at offsets: IndexSet) {
//        if let index = offsets.first {
//            let newItem = routineString[index]
//            modelContext.delete(newItem)
//            saveContext()
//            vModel.editedRoutine = newItem
//            vModel.editingRoutineIndex = index
//            vModel.deleteRoutine = true
//            vModel.showRedoButtonForLimitedTime()
//        }
//    }
//    
//    // Save the context after any changes
//    private func saveContext() {
//        do {
//            try modelContext.save()
//            print("Context saved successfully!")
//        } catch {
//            print("Failed to save context: \(error.localizedDescription)")
//        }
//    }
//    
//    // Add new or update existing reminder, and move it to the top of the list
//    func addOrUpdateReminder() {
//        if vModel.isEditing {
//            if vModel.title.isEmpty {
//                reminderString[vModel.editingReminderIndex ?? 0].status = vModel.selectedStatus
//                reminderString[vModel.editingReminderIndex ?? 0].colorHex = vModel.color.toHex() ?? "#FFFFFF"
//                reminderString[vModel.editingReminderIndex ?? 0].date = vModel.selectedDate
//                reminderString[vModel.editingReminderIndex ?? 0].time = vModel.selectedTime
//                reminderString[vModel.editingReminderIndex ?? 0].activities.name = vModel.emoji
//                reminderString[vModel.editingReminderIndex ?? 0].isEmoji = true
//                
//            } else {
//                reminderString[vModel.editingReminderIndex ?? 0].status = vModel.selectedStatus
//                reminderString[vModel.editingReminderIndex ?? 0].colorHex = vModel.color.toHex() ?? "#FFFFFF"
//                reminderString[vModel.editingReminderIndex ?? 0].date = vModel.selectedDate
//                reminderString[vModel.editingReminderIndex ?? 0].time = vModel.selectedTime
//                reminderString[vModel.editingReminderIndex ?? 0].activities.name = vModel.title
//                reminderString[vModel.editingReminderIndex ?? 0].isEmoji = false
//            }
//            vModel.isEditing = false
//            vModel.selectedTime =  Date()
//            vModel.selectedDate =  Date()
//            vModel.selectedStatus = .pending
//            vModel.color = Color.clear
//            vModel.title = ""
//        } else {
//            // new item
//            if vModel.title.isEmpty {
//                let newReminder = ReminderDataModel(
//                    id: UUID(), date: vModel.selectedDate,
//                    time: vModel.selectedTime, activities: ActivityEmoji(name: vModel.emoji),
//                    status: vModel.selectedStatus,
//                    colorHex: vModel.color.toHex() ?? "#FFFFFF",
//                    isEmoji: true)
//                modelContext.insert(newReminder)
//            } else {
//                let newReminder = ReminderDataModel(
//                    id: UUID(), date: vModel.selectedDate,
//                    time: vModel.selectedTime, activities: ActivityEmoji(name: vModel.title),
//                    status: vModel.selectedStatus,
//                    colorHex: vModel.color.toHex() ?? "#FFFFFF",
//                    isEmoji: false)
//                modelContext.insert(newReminder)
//                
//            }
//            vModel.title = ""
//        }
//        saveContext()
//    }
//    
//    func addCurrentDayActivity(){
//        guard let currentDay = currentDay.first else {return}
//        if vModel.isEditing {
//            if vModel.title.isEmpty {
//                if let newActivity = vModel.editeCurrentDayActivity {
//                    let newItem = ActivityEmoji(name: vModel.emoji)
//                    currentDay.activitiesEmoji.append(newItem)
//                    let newIndex = currentDay.activities.firstIndex(where: {$0.id == newActivity.id}) ?? 0
//                    currentDay.activities.remove(at: newIndex)
//                    
//                }
//                
//            } else {
//                if let newActivity = vModel.editeCurrentDayActivity {
//                    let newIndex = currentDay.activities.firstIndex(where: {$0.id == newActivity.id})
//                    currentDay.activities[newIndex ?? 0].name =  vModel.title
//                    currentDay.activities[newIndex ?? 0].colorHex = vModel.color.toHex() ?? "#FFFFFF"
//                }
//            }
//            vModel.editeCurrentDayActivity = nil
//            
//            print(".......working")
//        } else {
//            if vModel.title.isEmpty {
//                
//                let newItem = ActivityEmoji(name: vModel.emoji)
//                currentDay.activitiesEmoji.append(newItem)
//            } else {
//                print("adding title")
//                let newItem = ActivityEmoji(name: vModel.title)
//                currentDay.activities.append(newItem)
//            }
//        }
//        saveContext()
//        vModel.title = ""
//        vModel.color = Color.clear
//    }
//    
//}

//#Preview {
//    CreateReminderView(dismiss: .constant(true))
//}



//fileprivate struct ExiteButton: View {
//    @Binding var dismiss: Bool
//    var body: some View {
//        Button {
//            dismiss.toggle()
//        } label: {
//            SubHeaderIconView(iconName: AppConstants.IconNames.exitXmark)
//        }
//    }
//}
//fileprivate struct AddButton: View {
//    @Binding var createNewActivity: Bool
//    var body: some View {
//        Button {
//            withAnimation {
//                createNewActivity.toggle()
//            }
//        } label: {
//            if createNewActivity {
//                SubHeaderTitleView(title:"Cancel")
//            } else {
//                SubHeaderIconView(iconName: "plus")
//            }
//            
//            
//        }
//    }
//}

//fileprivate struct ActivityEmojiText: View {
//    @Environment(\.modelContext) private var modelContext // Access to SwiftData context
//    var vModel: CreateReminderViewModel
//    var currentDay: EasyStride?
//    private let gridItem:[GridItem] = Array(repeating: GridItem(.flexible()), count: 3)
//    var body: some View {
//        VStack {
//            if let currentDay = currentDay {
//                ForEach(currentDay.activities, id: \.self) { item in
//                    Text(item.name)
//                        .frame(maxWidth: .infinity, alignment: .leading)
//                        .padding()
//                        .cornerRadius(8)
//                }
//                .onDelete(perform: deleteActivity)
//                ListItem(vModel: vModel, currentDay: currentDay)
//                
//            }
//            
//            
//        } .listRowBackground(Color.clear)
//    }
//    
//    // Delete activity and save for redo
//    func deleteActivity(at indexSet: IndexSet) {
//        //        guard let index = indexSet.first else { return }
//        //        currentDay.activities.remove(at: index)
//        //        saveContext()
//        //
//    }
//    // Save the context after any changes
//    private func saveContext() {
//        do {
//            try modelContext.save() // Attempt to save the context
//            print("Context saved successfully!")
//        } catch {
//            print("Failed to save context: \(error.localizedDescription)") // Detailed error message
//        }
//    }
//}

//fileprivate struct ListItem: View {
//    @Environment(\.modelContext) private var modelContext // Access to SwiftData context
//    var vModel: CreateReminderViewModel
//    var currentDay: EasyStride
//    private let gridItem:[GridItem] = Array(repeating: GridItem(.flexible()), count: 3)
//    var body: some View {
//        LazyVGrid(columns: gridItem, spacing:  AppConstants.Spacing.medium) {
//            ForEach(currentDay.activitiesEmoji) { activity in
//                AddActivityCellView(activity: activity, activeDelete: false, smallImage: false, clear: false)
//                    .onTapGesture(count: 2) {
//                        deleteActivity(activity: activity)
//                    }
//            }
//            
//        }
//        .listRowBackground(Color.clear)
//        
//    }
//    // MARK: - Function 2: Delete an ActivityEmoji for a given key with status check
//    func deleteActivity( activity: ActivityEmoji) {
//        currentDay.activitiesEmoji.removeAll(where: {$0.id == activity.id})
//        saveContext()
//    }
//    // Save the context after any changes
//    private func saveContext() {
//        do {
//            try modelContext.save() // Attempt to save the context
//            print("Context saved successfully!")
//        } catch {
//            print("Failed to save context: \(error.localizedDescription)") // Detailed error message
//        }
//    }
//}
//fileprivate struct RoutineEmoji: View {
//    @Environment(\.modelContext) private var modelContext // Access to SwiftData context
//    @Query(filter: #Predicate<RoutineDataModel>{ item in item.isEmoji == true}) var routine: [RoutineDataModel]
//    private let gridItem:[GridItem] = Array(repeating: GridItem(.flexible()), count: 3)
//    var body: some View {
//        LazyVGrid(columns: gridItem, spacing:  AppConstants.Spacing.medium) {
//            ForEach(routine) { activity in
//                AddActivityCellView(activity: activity.title, activeDelete: false, smallImage: false, clear: false)
//                    .onTapGesture(count: 2) {
//                        deleteActivity(activity: activity)
//                    }
//            }
//            
//        }
//        .listRowBackground(Color.clear)
//        
//    }
//    // MARK: - Function 2: Delete an ActivityEmoji for a given key with status check
//    func deleteActivity( activity: RoutineDataModel) {
//        modelContext.delete(activity)
//        saveContext()
//    }
//    // Save the context after any changes
//    private func saveContext() {
//        do {
//            try modelContext.save() // Attempt to save the context
//            print("Context saved successfully!")
//        } catch {
//            print("Failed to save context: \(error.localizedDescription)") // Detailed error message
//        }
//    }
//}
//fileprivate struct RiminderEmoji: View {
//    @Environment(\.modelContext) private var modelContext // Access to SwiftData context
//    @Query(filter: #Predicate<ReminderDataModel>{ item in item.isEmoji == true}) var reminder: [ReminderDataModel]
//    private let gridItem:[GridItem] = Array(repeating: GridItem(.flexible()), count: 3)
//    var body: some View {
//        LazyVGrid(columns: gridItem, spacing:  AppConstants.Spacing.medium) {
//            ForEach(reminder) { activity in
//                AddActivityCellView(activity: activity.activities, activeDelete: false, smallImage: false, clear: false)
//                    .onTapGesture(count: 2) {
//                        deleteActivity(activity: activity)
//                    }
//            }
//            
//        }
//        .listRowBackground(Color.clear)
//        
//    }
//    // MARK: - Function 2: Delete an ActivityEmoji for a given key with status check
//    func deleteActivity( activity: ReminderDataModel) {
//        modelContext.delete(activity)
//        saveContext()
//    }
//    // Save the context after any changes
//    private func saveContext() {
//        do {
//            try modelContext.save() // Attempt to save the context
//            print("Context saved successfully!")
//        } catch {
//            print("Failed to save context: \(error.localizedDescription)") // Detailed error message
//        }
//    }
//}
