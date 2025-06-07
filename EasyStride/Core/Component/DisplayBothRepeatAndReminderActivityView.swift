
import SwiftUI
import SwiftData
import Lottie
import UIKit

// MARK: - DisplayBothRepeatAndReminderActivityView
/// A view to display repeated and reminder activities in a scrollable, draggable interface.
struct DisplayBothRepeatAndReminderActivityView: View {
    // MARK: - Properties
    let colorScheme: ColorScheme
    var activity: [ActivityTaskModel]
    let currentDay: EasyStride?
    
//    var mainVModel: MainViewModel
    @State var settingVModel: SettingViewModel

    // MARK: - Body
    var body: some View {
        ZStack {
            ScrollView(showsIndicators: false) {
                LazyVStack {
                    ForEach(activity) { activity in
                        DisplayTodayActivityCellView(activity: activity, currentDay: currentDay, opacity: settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? true : false : settingVModel.backgroundColor() == .dark ? true : false, enableVibration: settingVModel.inAppHaptics)
                    }
                }
                .padding()
            }
        }
    }
}

#Preview {
    
}
