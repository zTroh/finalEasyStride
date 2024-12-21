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
                ForEach(repeatedActivityModel.selectedDays, id: \.self) { day in
                    SmallStringButtonView(title: "\(day)")
                }
            }
            MidStringView(title: repeatedActivityModel.title.name)
            
        }
    }
}

#Preview {
//    RepeatedActivityCellView()
}
