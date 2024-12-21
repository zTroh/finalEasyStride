//
//  SelectColorView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/23/24.
//

import SwiftUI

struct SelectColorView: View {
    @Binding var color: Color
    let colors = [Color.blue, Color.green,Color.red,Color.orange,Color.black]
    var body: some View {
        ForEach(colors, id: \.self){ colorItem in
            Button {
                color = colorItem
            }label: {
                Circle()
                    .fill(colorItem)
                    .frame(width: 30, height: 30)
            }
        }
    }
}

#Preview {
    SelectColorView(color: .constant(Color.clear))
}
