//
//  RepeatedActivityCellView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

import SwiftUI

struct RepeatedActivityCellView: View {
    var repeatedActivityModel: RoutineDataModel
    var complete: Bool?
    var body: some View {
        VStack {
            HStack {
                ForEach(repeatedActivityModel.selectedDays.split(separator: ",").map { String($0) }, id: \.self) { day in
                    SmallStringButtonView(title: DayOfWeek.name(from: day))
                }
            }
            MidStringView(title: repeatedActivityModel.title.name)
            
        }
    }
}

#Preview {
//    RepeatedActivityCellView()
}
