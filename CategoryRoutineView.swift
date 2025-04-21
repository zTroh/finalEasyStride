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
                    CategoryRoutineDetailsView(title: routine.activityText, note: routine.notes, selectedDays: routine.selectedDays, endingTime: routine.endDate)
                }
                // Category pills
                if let category = routine.category, !category.isEmpty {
                    CateroyListView(categoryList: category)
                }
                
            }.activityBackgroundWithOverlay(
                resolvedColor: clearBackground(),
                strokeColor: resolvedColor,
                opacity: backgroundOpacity()
            ).cornerRadius(AppConstants.Sizes.cornerRadius)
            // Expanded Content
            if let notes = routine.notes, !notes.isEmpty, isExpanded {
                SubTextView(title: notes, color: noteColor())
                    .padding()
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .background(fullBackgroundOpacity())
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        .onTapGesture {
            withAnimation { isExpanded.toggle() }
        }
        
    }
}
extension CategoryRoutineView {
    // MARK: - Helper: Set opacity based on selected navigation page
    private func fullBackgroundOpacity() -> Color {
        return  settingVModel.backgroundColor() == .dark ? resolvedColor.opacity(AppConstants.OpacityTests.background) : Color(AppConstants.Colors.notePadColor)
    }
    private func backgroundOpacity() -> Double {
        return  settingVModel.backgroundColor() == .dark ?  AppConstants.OpacityTests.background  : 9
    }
    private func noteColor() -> Color {
        settingVModel.backgroundColor() == .dark ? .white : .black
    }
    // MARK: - Helper: Set opacity based on selected navigation page
    private func clearBackground() -> Color {
        settingVModel.backgroundColor() == .dark ? Color.clear : resolvedColor
    }
    private func noteMainItemColor() -> Color {
        settingVModel.backgroundColor() == .dark ? .white : getTextColor(for: resolvedColor)
        
    }
    private var resolvedColor: Color {
        Color(hex: routine.colorHex) ?? .gray
    }
}

//#Preview {
//    CategoryRoutineView(settingVModel: <#SettingViewModel#>, routine: <#RoutineDataModel#>, modelController: <#ModelContext#>, mainVModel: <#MainViewModel#>)
//}
