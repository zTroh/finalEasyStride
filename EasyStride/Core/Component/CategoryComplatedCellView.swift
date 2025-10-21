//
//  CategoryComplatedCellView.swift
//  EasyStride
//
//  Created by Zlanny on 4/21/25.
//

import SwiftUI
import SwiftData

struct CategoryComplatedCellView: View {
    @State var settingVModel: SettingViewModel
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    let activity: ActivityTaskModel
    @State private var isExpanded: Bool = true
    var body: some View {
        VStack(alignment: .leading) {
            VStack(alignment: .leading) {
				HStack(spacing: AppConstants.Spacing.small)  {
					StatusIndicatorView(
						color: indicatorColor(
							activityType: .today
						)
					)

					CalendarActivityDetailView(
						title: activity.activityText,
						note: activity.notes,
						status: .complete,
						time: activity.complationTime,
						dayWeek: activity.startTime,
						color: getTextColor(for: resolvedColor(for: activity.colorHex))
					)
					CheckBoxIconView(iconName: .complete)
				}
                if let category = activity.category, !category.isEmpty {
                    CateroyListView(categoryList: category)
                }
            }
            // Expanded notes
            if let notes = activity.notes, !notes.isEmpty, isExpanded {
                Divider()
                SubTextView(title: notes, color: getTextColor(for: resolvedColor(for: activity.colorHex)))
            }
        }
        .padding(AppConstants.Spacing.small)
        .background(resolvedColor(for: activity.colorHex))
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        .listRowInsets(.init(top: AppConstants.Spacing.small, leading: 16, bottom: 0, trailing: 16))
        .onTapGesture {
			withAnimation {
				if settingVModel.inAppHaptics {
					triggerVibration(for: .impactOccurred)
				}
				isExpanded.toggle()
			}
        }
    }
}


//#Preview {
//    CategoryComplatedCellView()
//}
