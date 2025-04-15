//
//  CalendarComplatedActivityCellView.swift
//  EasyStride
//
//  Created by Zlanny on 4/15/25.
//

import SwiftUI

struct CalendarComplatedActivityCellView: View {
    let activity: ActivityTaskModel
    @State private var isExpanded: Bool = false
    var body: some View {
        VStack(alignment: .leading){
        VStack {
            CalendarActivityDetailView(title:activity.activityText, note: activity.notes, status: activity.isComplete, time: activity.isComplete == .complete ? activity.complationTime : activity.startTime, dayWeek: activity.startTime,color: getTextColor(for: resolvedColor))
                
            if let category = activity.category, category.count > 0  {
                CateroyListView(categoryList: category)
            }
        }
        .activityBackgroundWithOverlay(resolvedColor: resolvedColor, strokeColor: resolvedColor, opacity: 9)
            // Expanded Content
            if let notes = activity.notes, !notes.isEmpty, isExpanded {
                SubTextView(title: notes, color: .black)
                    .padding()
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
    }
        .background(Color(AppConstants.Colors.notePadColor))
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

}

//#Preview {
//    CalendarComplatedActivityCellView()
//}
