//
//  CategoryRoutineView.swift
//  EasyStride
//
//  Created by Zlanny on 4/21/25.
//

import SwiftUI
import SwiftData

struct CategoryRoutineView: View {
    @State var settingVModel: SettingViewModel
    let routine: RoutineDataModel
    let modelController: ModelContext
    @State var mainVModel: MainViewModel
    @State private var isExpanded: Bool = false
    
    var body: some View {
        VStack(alignment: .leading) {
            // MARK: Main Cell Layout
            VStack   {
                HStack(alignment: .top, spacing: AppConstants.Spacing.small) {
                    StatusIndicatorView(color: AppConstants.Colors.routine)
                    // Reminder title + notes + time
                    CategoryRoutineDetailsView(title: routine.activityText, note: routine.notes, selectedDays: routine.selectedDays,endingTime: routine.endDate, color: getTextColor(for: resolvedColor))
                }
                // Category pills
                if let category = routine.category, !category.isEmpty {
                    CateroyListView(categoryList: category)
                }
                
            }.activityBackgroundWithOverlay(
                resolvedColor: resolvedColor,
                strokeColor: resolvedColor,
                opacity:  9
            ).cornerRadius(AppConstants.Sizes.cornerRadius)
            // Expanded Content
            if let notes = routine.notes, !notes.isEmpty, isExpanded {
                SubTextView(title: notes, color: .black)
                    .padding()
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .background(Color(AppConstants.Colors.notePadColor))
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        .onTapGesture {
            withAnimation { isExpanded.toggle() }
        }
        
    }
}
extension CategoryRoutineView {
    private var resolvedColor: Color {
        Color(hex: routine.colorHex) ?? .gray
    }
}

//#Preview {
//    CategoryRoutineView(settingVModel: <#SettingViewModel#>, routine: <#RoutineDataModel#>, modelController: <#ModelContext#>, mainVModel: <#MainViewModel#>)
//}
