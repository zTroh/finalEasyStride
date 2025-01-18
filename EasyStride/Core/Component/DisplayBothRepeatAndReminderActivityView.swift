
import SwiftUI
import SwiftData
import Lottie
import UIKit

// MARK: - DisplayBothRepeatAndReminderActivityView
/// A view to display repeated and reminder activities in a scrollable, draggable interface.
struct DisplayBothRepeatAndReminderActivityView: View {
    // MARK: - Properties
    let riminders: [ReminderDataModel]
    let routines: [RoutineDataModel]
    let currentDay: EasyStride?
    let currentActivities: [ActivityTaskModel]
    @Binding var selectedReminder: ReminderDataModel?
    @Binding var selectedRoutine: RoutineDataModel?
//    var mainVModel: MainViewModel
    @Binding var showingInspector: Bool

    // MARK: - Body
    var body: some View {
        ZStack {
            ScrollView {
                LazyVStack {
                    // Render Reminder Items
                    if !riminders.isEmpty {
                        ForEach(riminders) { reminder in
                            DisplayReminderCellView(currentActivities: currentActivities, reminder: reminder, currentDay: currentDay)
                                .onTapGesture {
                                    triggerVibration(for: .impactOccurred)
                                    selectedReminder = reminder
                                    showingInspector.toggle()
                                }
                            
                        }
                    }
                    // Render Routine Items
                    if !routines.isEmpty {
                        ForEach(routines) { routine in
                            DisplayRoutineCellView(currentActivities: currentActivities, routine: routine, currentDay: currentDay)
                                .onTapGesture {
                                    triggerVibration(for: .impactOccurred)
                                    selectedRoutine = routine
                                    showingInspector.toggle()
                                }
                        }
                    }
                }
                .padding()
            }
        }
        .padding(.vertical)
    }
}

#Preview {
    
}
