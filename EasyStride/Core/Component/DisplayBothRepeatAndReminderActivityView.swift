
import SwiftUI
import SwiftData
import Lottie
import UIKit

// MARK: - DisplayBothRepeatAndReminderActivityView
/// A view to display repeated and reminder activities in a scrollable, draggable interface.
struct DisplayBothRepeatAndReminderActivityView: View {
    // MARK: - Properties
    var homeVModel: HomeViewModel
    let riminders: [ReminderDataModel]
    let routines: [RoutineDataModel]
    let currentDay: EasyStride?
    var mainVModel: MainViewModel
    @Binding var showingInspector: Bool
    @Environment(\.modelContext) private  var modelContext: ModelContext

    // MARK: - Body
    var body: some View {
        ZStack {
            ScrollView {
                LazyVStack {
                    // Render Reminder Items
                    if !riminders.isEmpty {
                        ForEach(riminders) { reminder in
                            DisplayReminderCellView(reminder: reminder, currentDay: currentDay, modelContext: modelContext)
                                .onTapGesture {
                                    triggerVibration(for: .impactOccurred)
                                    homeVModel.selectedReminder = reminder
                                    showingInspector.toggle()
                                }
                            
                        }
                    }
                    // Render Routine Items
                    if !routines.isEmpty {
                        ForEach(routines) { routine in
                            DisplayRoutineCellView(routine: routine, currentDay: currentDay, modelContext: modelContext)
                                .onTapGesture {
                                    triggerVibration(for: .impactOccurred)
                                    homeVModel.selectedRoutine = routine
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
