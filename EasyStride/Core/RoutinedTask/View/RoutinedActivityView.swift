//
//  RepeatedActivityView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//
import SwiftUI
import Combine
import SwiftData

struct RoutinedActivityView: View {
    @State private var vModel = CreateReminderViewModel()
    /// Query for fetching routines filtered by the current day's predicate.
    @Query(filter: RoutineDataModel.nunDeletedItemsPredicate()) private var routines: [RoutineDataModel]
    /// Query for fetching the current day's EasyStride data.
    @Query(filter: EasyStride.currentPredicate()) private var currentDay: [EasyStride]
    @State var showSingleScreen: Bool = true
    @Environment(\.modelContext) private var modelContext // Access
    @Environment(MainViewModel.self)  private var mainVModel: MainViewModel
    @State private var alertOptions: [AlertTime] = AlertTime.allCases
    @State private var selectedAlert: AlertTime = .none
    @State private var addRoutine = false

    var body: some View {
        ZStack {
            if routines.isEmpty {
                ContentUnavailableView(" No Routines", systemImage: "tray.and.arrow.down.fill", description: Text("Tap to add routine +")
                )
                .onTapGesture {
                    withAnimation {
                        addRoutine.toggle()
                    }
                }
            } else {
                List {
                    ForEach(routines) { routine in
                        RoutineCellView(routine: routine, currentDay: currentDay.first, opacity: 9, modelContext: modelContext)
                            .swipeActions {
                                
                                Button {
                                    withAnimation(.default) {
//                                        deleteActivity(activity)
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
        .navigationTitle("Routine")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(content: {
            ToolbarItem(placement: .topBarTrailing) {
                HStack {
                        AddButton(createNewActivity: $addRoutine)
                }
            }
        })
        .sheet(isPresented: $addRoutine) {
            reminderInputView()
                .presentationDetents([.medium, .large])
        }
            
        }
    // Helper function for input view
    private func reminderInputView() -> some View {
        VStack {
                SelectDaysOfTheWeekView(selectedDays: $vModel.selectedDays)
            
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
                addOrUpdateReActivity()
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

    func complate(_ reminder: RoutineDataModel) {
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
    func addOrUpdateReActivity() {
            if vModel.title.isEmpty {
  
            } else {
                mainVModel.incrementLiveActivitySize()
                let newActivity = RoutineDataModel(id: UUID(), date: Date(), time: vModel.selectedTime, status: .pending, title: vModel.title, selectedDays: vModel.selectedDays.map { "\($0.rawValue)" }.joined(separator: ","), colorHex: vModel.color.toHex() ?? "#FFFFFF",isEmoji: false, isDeleted: false)
                modelContext.insert(newActivity)
            }
            vModel.title = ""
        
        saveContext()
    }
}
// Time Formatter for displaying selected time
var timeFormatter: DateFormatter {
    let formatter = DateFormatter()
    formatter.timeStyle = .short
    return formatter
}

#Preview {
    RoutinedActivityView()
        .environment(RepeatedActivityViewModel())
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

// Helper function to map `[String]` (like ["1", "3"]) to human-readable day names
func formatSelectedDays(_ selectedDays: [String]) -> String {
    selectedDays.compactMap { dayString in
        if let dayInt = Int(dayString), let dayOfWeek = DayOfWeek(rawValue: dayInt) {
            return dayOfWeek.day.capitalized // Get user-friendly day name
        }
        return nil
    }
    .joined(separator: ", ") // Combine with a comma
}
