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
    @Query(filter: ReminderDataModel.nunDeletedItemsPredicate()) private var reminders: [ReminderDataModel]
//    @Query(filter: #Predicate<ReminderDataModel>{ item in item.isEmoji == false}) var reminderString: [ReminderDataModel]
    /// Query for fetching the current day's EasyStride data.
    @Query(filter: EasyStride.currentPredicate()) private var currentDay: [EasyStride]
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
                    ReminderCellView(reminder: reminder, currentDay: currentDay.first, opacity: 9, modelContext: modelContext)
                        .swipeActions {
                            
                            Button {
                                withAnimation(.default) {
//                                   
                                }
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
                    
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }
            .listStyle(.grouped)
        }
    }
        .navigationTitle("Reminder")
        .navigationBarTitleDisplayMode(.inline)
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
  
        } else {
            // new item
            if !vModel.title.isEmpty  {
                mainVModel.incrementLiveActivitySize()
                let newReminder = ReminderDataModel(
                    id: UUID(), date: vModel.selectedDate,
                    time: vModel.selectedTime, text: vModel.title,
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
