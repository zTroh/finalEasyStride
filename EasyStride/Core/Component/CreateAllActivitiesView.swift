//
//  CreateAllActivitiesView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/23/24.
//

import SwiftUI

struct CreateAllActivitiesView: View {
    @Binding var displayRemider: Bool
    var body: some View {
        VStack(alignment: .trailing, spacing: 30) {
            Button{
                withAnimation {
                    displayRemider.toggle()
                }
            } label: {
                HeaderIconView(iconName:"plus.circle.fill")
            }
                
        }
    }
}

#Preview {
    CreateAllActivitiesView(displayRemider: .constant(true))
}
