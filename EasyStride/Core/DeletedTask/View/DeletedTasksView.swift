//
//  ComplatedTasksView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 12/17/24.
//

import SwiftUI
import Combine
import SwiftData

struct DeletedTasksView: View {
    var body: some View {
        ContentUnavailableView("Exciting Updates!",
                               systemImage: AppConstants.IconNames.hourglass,
                               description: Text("This feature is currently under development. Stay tuned!")
        )
    }
   
}

#Preview {
    DeletedTasksView()
}
