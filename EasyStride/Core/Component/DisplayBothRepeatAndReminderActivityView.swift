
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
//    var mainVModel: MainViewModel
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel

    // MARK: - Body
    var body: some View {
        ZStack {
            ScrollView {
                LazyVStack {
                    ForEach(activity) { activity in
                        DisplayTodayActivityCellView(activity: activity, currentDay: currentDay, opacity: settingVModel.backgroundColor() == .dark ? true : false)
                    }
                }
                .padding()
            }
        }
    }
}

#Preview {
    
}
