//
//  DefaultRoutineActivityView.swift
//  EasyStride
//
//  Created by Zlanny on 4/19/25.
//

import SwiftUI

struct DefaultRoutineActivityCellView: View {
    let activity: RoutineDataModel
    let selectedDate: Date
    @State private var isExpanded: Bool = false
    var body: some View {
        VStack(alignment: .leading){
        VStack {
            HStack(spacing: AppConstants.Spacing.small) {
                StatusIndicatorView(color: AppConstants.Colors.routine)
                DefaultRoutineDetailsView(title: activity.activityText, note: activity.notes, selectedDays: activity.selectedDays, time: activity.time, selectedDate: selectedDate, endDate: activity.endDate, color:  getTextColor(for: resolvedColor))
                CheckBoxIconView(iconName: .pending)
        }
            if let category = activity.category, category.count > 0  {
                CateroyListView(categoryList: category)
            }
    }
        .activityBackgroundWithOverlay(resolvedColor: resolvedColor, strokeColor: resolvedColor, opacity: 9)
        .cornerRadius(AppConstants.Sizes.cornerRadius)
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
//    DefaultRoutineActivityView()
//}
