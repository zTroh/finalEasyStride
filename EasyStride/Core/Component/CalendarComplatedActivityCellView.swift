//
//  CalendarComplatedActivityCellView.swift
//  EasyStride
//
//  Created by Zlanny on 4/15/25.
//

import SwiftUI

struct CalendarComplatedActivityCellView: View {
    @State var settingVModel: SettingViewModel
    let navPage: CalendarNagivationPage
    let activity: ActivityTaskModel
    @State private var isExpanded: Bool = false
    var body: some View {
        VStack(alignment: .leading){
        VStack {
         HStack(spacing: AppConstants.Spacing.small) {
             CalendarActivityDetailView(title:activity.activityText, note: activity.notes, status: activity.isComplete, time: activity.isComplete == .complete ? activity.complationTime : activity.startTime, dayWeek: activity.startTime, color: noteMainItemColor(for: navPage))
//             CheckBoxIconView(iconName: .complete)
            }
            if let category = activity.category, category.count > 0  {
                CateroyListView(categoryList: category)
            }
        }
        .activityBackgroundWithOverlay(resolvedColor: clearBackground(for: navPage), strokeColor: resolvedColor, opacity: backgroundOpacity(for: navPage))
            // Expanded Content
            if let notes = activity.notes, !notes.isEmpty, isExpanded {
                SubTextView(title: notes, color: noteColor(for: navPage))
                    .padding()
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
    }
        .background(FullBackgroundOpacity(for: navPage))
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        .onTapGesture {
            withAnimation {
                isExpanded.toggle()
            }
        }
        
    }

    private var resolvedColor: Color {
        Color(hex: activity.colorHex) ?? .gray
    }
    // MARK: - Helper: Set opacity based on selected navigation page
       private func backgroundOpacity(for page: CalendarNagivationPage) -> Double {
           switch page {
           case .week: return settingVModel.backgroundColor() == .dark ?  AppConstants.OpacityTests.background  : 9
           case .month: return 9    // Softer in month view
           }
       }
    
    // MARK: - Helper: Set opacity based on selected navigation page
       private func FullBackgroundOpacity(for page: CalendarNagivationPage) -> Color {
           switch page {
           case .week: return settingVModel.backgroundColor() == .dark ? resolvedColor.opacity(AppConstants.OpacityTests.background) : Color(AppConstants.Colors.notePadColor)
           case .month: return  Color(AppConstants.Colors.notePadColor)    // Softer in month view
           }
       }
    // MARK: - Helper: Set opacity based on selected navigation page
       private func clearBackground(for page: CalendarNagivationPage) -> Color {
           switch page {
           case .week: return settingVModel.backgroundColor() == .dark ? Color.clear : resolvedColor
           case .month: return  resolvedColor    // Softer in month view
           }
       }

       private func noteColor(for page: CalendarNagivationPage) -> Color {
           switch page {
           case .week: return settingVModel.backgroundColor() == .dark ? .white : .black
           case .month: return  .black   // Softer in month view
           }
       }
    private func noteMainItemColor(for page: CalendarNagivationPage) -> Color {
        switch page {
        case .week: return settingVModel.backgroundColor() == .dark ? .white : getTextColor(for: resolvedColor)
        case .month: return  .black   // Softer in month view
        }
    }

}

//#Preview {
//    CalendarComplatedActivityCellView()
//}
