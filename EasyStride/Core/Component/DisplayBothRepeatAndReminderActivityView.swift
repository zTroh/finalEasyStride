
import SwiftUI
import SwiftData
import Lottie
import UIKit

// MARK: - DisplayBothRepeatAndReminderActivityView
/// A view to display repeated and reminder activities in a scrollable, draggable interface.
struct DisplayBothRepeatAndReminderActivityView: View {
    // MARK: - Properties
    @Query(filter: ActivityTaskModel.returnRminderAndRoutines(), animation: .bouncy) private var activity: [ActivityTaskModel]
    
    let currentDay: EasyStride?
    @Binding var selectedReminder: ReminderDataModel?
    @Binding var selectedRoutine: RoutineDataModel?
//    var mainVModel: MainViewModel
    @Binding var showingInspector: Bool

    // MARK: - Body
    var body: some View {
        ZStack {
            ScrollView {
                LazyVStack {
                    ForEach(activity) { activity in
                        ActivityItemView(activity: activity, currentDay: currentDay)
                    }
                }
                .padding()
                .onAppear{
                    print("thanks")
                }
            }
        }
        .padding(.vertical)
    }
}

#Preview {
    
}
