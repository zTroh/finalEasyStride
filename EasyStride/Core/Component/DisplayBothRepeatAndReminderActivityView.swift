
import SwiftUI
import SwiftData
import Lottie
import UIKit

// MARK: - DisplayBothRepeatAndReminderActivityView
/// A view to display repeated and reminder activities in a scrollable, draggable interface.
struct DisplayBothRepeatAndReminderActivityView: View {
    // MARK: - Properties
    var activity: [ActivityTaskModel]
    let currentDay: EasyStride?
    @Binding var selectedActivity: ActivityTaskModel?
//    var mainVModel: MainViewModel
    @Binding var showingInspector: Bool

    // MARK: - Body
    var body: some View {
        ZStack {
            ScrollView {
                LazyVStack {
                    ForEach(activity) { activity in
                        ActivityItemView(activity: activity, currentDay: currentDay, opacity: false)
                            .onTapGesture {
                                triggerVibration(for: .impactOccurred)
                                selectedActivity = activity
                                showingInspector.toggle()
                            }
                    }
                }
                .padding()
            }
        }
    }
}

#Preview {
    
}
