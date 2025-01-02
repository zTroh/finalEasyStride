//
//  ReminderView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 12/17/24.
//

import SwiftUI
import Combine
import SwiftData


struct ReminderView: View {
    @State private var vModel = CreateReminderViewModel()
    @Query var reminders: [ReminderDataModel]
    @Query(filter: #Predicate<ReminderDataModel>{ item in item.isEmoji == false}) var reminderString: [ReminderDataModel]
    @Environment(MainViewModel.self)  private var mainVModel: MainViewModel
    @State var showSingleScreen: Bool = true
    @Environment(\.modelContext) private var modelContext // Access
    @State private var alertOptions: [AlertTime] = AlertTime.allCases
    @State private var selectedAlert: AlertTime = .none
    @State private var addReinder = false

    var body: some View {
        ZStack {
        if reminders.isEmpty {
            ContentUnavailableView(" No Reminder", systemImage: "tray.and.arrow.down.fill", description: Text("Tap to add routine +")
            )
            .onTapGesture {
                withAnimation {
                    addReinder.toggle()
                }
            }
        } else {
            List {
                ForEach(reminders) { reminder in
                    HStack() {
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
                            SubTextView(title:getMonthAndYear(from: reminder.date),color: getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray))
                            SubTextView(title: getTime(from: reminder.time ?? Date()),color: getTextColor(for: Color(hex: reminder.colorHex) ?? Color.gray))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        CheckBoxIconView(iconName:  reminder.status)
                            .colorMultiply(reminder.status == .complete ? Color.green : Color.white)
                            .overlay{
                                Circle()
                                    .stroke(Color.white, lineWidth: 2)
                            }
                            .onTapGesture {
                                withAnimation {
                                    complate(reminder)
                                    
                                }
                            }
                    }
                    .swipeActions {
                        
                        Button {
                            
                        } label: {
                            HeaderIconView(iconName: AppConstants.IconNames.trashCan)
                        }
                        .tint(.red)
                        Button {
                            
                        } label: {
                            HeaderIconView(iconName: AppConstants.IconNames.edit)
                        }
                        .tint(.green)
                    }
                    .padding(10)
                    .background(Color(hex: reminder.colorHex) ?? Color.gray)
                    .cornerRadius(AppConstants.Sizes.cornerRadius)
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }
            .listStyle(.grouped)
        }
    }
        .navigationTitle("Reminder")
        .toolbar(content: {
            ToolbarItem(placement: .topBarTrailing) {
                HStack {
                    AddButton(createNewActivity: $addReinder)
                }
            }
        })
        .sheet(isPresented: $addReinder) {
            reminderInputView()
                .presentationDetents([.medium, .large])
        }

    }
    private func reminderInputView() -> some View {
        VStack {
            SelectActivityView(vModel: vModel, title: $vModel.title, emoji: $vModel.emoji)
            Divider()
            SelectTimeView(startDate: $vModel.selectedTime)
            if vModel.typeOfActivity == .remind {
                SelectDateView(selectedDate: $vModel.selectedDate)
            }
            Divider()
            HStack {
                ColorPicker(selection: $vModel.color) {
                    MidStringView(title: "Color")
                }
                SelectColorView(color: $vModel.color)
            }
            Divider()
            Button {
                addOrUpdateReminder()
            } label: {
                HStack {
                    SettingSectionIconView(iconName: "square.and.arrow.down")
                    MidStringView(
                        title: vModel.isEditing ? "Update" : "Add")
                }
                .frame(maxWidth: .infinity)
            }
            .customButtonStyle(color: nil, backGroundColor: Color.green)
            .safeAreaPadding(.bottom)
        }
        .padding()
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
    func addOrUpdateReminder() {
        if vModel.isEditing {
            if vModel.title.isEmpty {
                reminderString[vModel.editingReminderIndex ?? 0].status = vModel.selectedStatus
                reminderString[vModel.editingReminderIndex ?? 0].colorHex = vModel.color.toHex() ?? "#FFFFFF"
                reminderString[vModel.editingReminderIndex ?? 0].date = vModel.selectedDate
                reminderString[vModel.editingReminderIndex ?? 0].time = vModel.selectedTime
                reminderString[vModel.editingReminderIndex ?? 0].activities.name = vModel.emoji
                reminderString[vModel.editingReminderIndex ?? 0].isEmoji = true
                
            } else {
                reminderString[vModel.editingReminderIndex ?? 0].status = vModel.selectedStatus
                reminderString[vModel.editingReminderIndex ?? 0].colorHex = vModel.color.toHex() ?? "#FFFFFF"
                reminderString[vModel.editingReminderIndex ?? 0].date = vModel.selectedDate
                reminderString[vModel.editingReminderIndex ?? 0].time = vModel.selectedTime
                reminderString[vModel.editingReminderIndex ?? 0].activities.name = vModel.title
                reminderString[vModel.editingReminderIndex ?? 0].isEmoji = false
            }
            vModel.isEditing = false
            vModel.selectedTime =  Date()
            vModel.selectedDate =  Date()
            vModel.selectedStatus = .pending
            vModel.color = Color.clear
            vModel.title = ""
        } else {
            // new item
            if vModel.title.isEmpty {
                let newReminder = ReminderDataModel(
                    id: UUID(), date: vModel.selectedDate,
                    time: vModel.selectedTime, activities: ActivityEmoji(name: vModel.emoji),
                    status: vModel.selectedStatus,
                    colorHex: vModel.color.toHex() ?? "#FFFFFF",
                    isEmoji: true)
                modelContext.insert(newReminder)
            } else {
                mainVModel.incrementLiveActivitySize()
                print("incrementLiveActivitySize \(mainVModel.liveActivitySize)")
                let newReminder = ReminderDataModel(
                    id: UUID(), date: vModel.selectedDate,
                    time: vModel.selectedTime, activities: ActivityEmoji(name: vModel.title),
                    status: vModel.selectedStatus,
                    colorHex: vModel.color.toHex() ?? "#FFFFFF",
                    isEmoji: false)
                modelContext.insert(newReminder)
                
            }
            vModel.title = ""
        }
        saveContext()
    }
}

#Preview {
    ReminderView()
}
fileprivate struct AddButton: View {
    @Binding var createNewActivity: Bool
    var body: some View {
        Button {
            withAnimation {
                createNewActivity.toggle()
            }
        } label: {
            if createNewActivity {
                SubHeaderTitleView(title:"Cancel")
            } else {
                SubHeaderIconView(iconName: "plus")
            }
            
            
        }
    }
}
