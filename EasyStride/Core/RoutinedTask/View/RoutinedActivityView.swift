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
//    @State private var vModel = AddActivityModelView()
//    /// Query for fetching routines filtered by the current day's predicate.
//    @Query(filter: RoutineDataModel.nunDeletedItemsPredicate()) private var routines: [RoutineDataModel]
//    /// Query for fetching the current day's EasyStride data.
//    @Query(filter: EasyStride.currentPredicate()) private var currentDay: [EasyStride]
//    @State var showSingleScreen: Bool = true
//    @Environment(\.modelContext) private var modelContext // Access
//    @Environment(MainViewModel.self)  private var mainVModel: MainViewModel
//    @State private var alertOptions: [AlertTime] = AlertTime.allCases
//    @State private var selectedAlert: AlertTime = .none
//    @State private var addRoutine = false
//    /// All curent day activities
//    @Query(filter: ActivityTaskModel.currentPredicate()) private var currentActivities: [ActivityTaskModel]
    var body: some View {
        Text("Hello, World!")
//        ZStack {
//            if routines.isEmpty {
//                ContentUnavailableView(" No Routines", systemImage: "tray.and.arrow.down.fill", description: Text("Tap to add routine +")
//                )
//                .onTapGesture {
//                    withAnimation {
//                        addRoutine.toggle()
//                    }
//                }
//            } else {
//                List {
//                    ForEach(routines) { routine in
//                        RoutineCellView(routine: routine, currentDay: currentDay.first, opacity: 9, modelContext: modelContext, currentActivities: currentActivities)
//                            .swipeActions {
//                                
//                                Button {
//                                    withAnimation(.default) {
////                                        deleteActivity(activity)
//                                    }
//                                } label: {
//                                    HeaderIconView(iconName: AppConstants.IconNames.trashCan)
//                                }
//                                .tint(.red)
//                                Button {
//                                    
//                                } label: {
//                                    HeaderIconView(iconName: AppConstants.IconNames.edit)
//                                }
//                                .tint(.green)
//                            }
//                    }
//                    .listRowBackground(Color.clear)
//                    .listRowSeparator(.hidden)
//                }
//                .listStyle(.grouped)
//                
//
//            }
//        }
//        .navigationTitle("Routine")
//        .navigationBarTitleDisplayMode(.inline)
//        .toolbar(content: {
//            ToolbarItem(placement: .topBarTrailing) {
//                HStack {
//                        AddButton(createNewActivity: $addRoutine)
//                }
//            }
//        })
//        .sheet(isPresented: $addRoutine) {
//            reminderInputView()
//                .presentationDetents([.medium, .large])
//        }
            
        }
//    // Helper function for input view
//    private func reminderInputView() -> some View {
//        VStack(spacing: AppConstants.Spacing.medium) {
//            SelectActivityView(vModel: vModel, title: $vModel.activityString)
//            SelectDaysOfTheWeekView(selectedDays: $vModel.selectedDays)
//            Divider()
//            SelectTimeView(startDate: $vModel.selectedTime)
//            Divider()
//            HStack {
//                ColorPicker(selection: $vModel.color) {
//                    MidStringView(title: "Color")
//                }
//                SelectColorView(color: $vModel.color)
//            }
//            Divider()
//            Button {
//                addOrUpdateReActivity()
//            } label: {
//                HStack {
//                    SettingSectionIconView(iconName: "square.and.arrow.down")
//                    MidStringView(
//                        title: "Add")
//                }
//                .frame(maxWidth: .infinity)
//            }
//            .customButtonStyle(color: nil, backGroundColor: Color.green)
//            .safeAreaPadding(.bottom)
//        }
//        .padding()
//    }
//
//    func complate(_ reminder: RoutineDataModel) {
//        if reminder.status == .complete {
//            let newItem = reminder
//            newItem.status = .pending
//
//        } else {
//            let newItem = reminder
//            newItem.status = .complete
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
//    func addOrUpdateReActivity() {
//                mainVModel.incrementLiveActivitySize()
//        let newActivity = RoutineDataModel(id: UUID(), startDate: Date(), time: vModel.selectedTime, status: .pending, statusString: "", title: vModel.activityString, selectedDays: vModel.selectedDays.map { "\($0.rawValue)" }.joined(separator: ","), colorHex: vModel.color.toHex() ?? "#FFFFFF", isDeleted: false)
//                modelContext.insert(newActivity)
//            
//        vModel.activityString = ""
//        
//        saveContext()
//    }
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
            return dayOfWeek.day.capitalized 
        }
        return nil
    }
    .joined(separator: ", ") // Combine with a comma
}
