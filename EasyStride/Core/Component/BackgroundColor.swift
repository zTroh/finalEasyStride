//
//  BackgroundColor.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/28/24.
//

import SwiftUI

struct BackgroundColor: View {
    private let colorPhase = [Color.red, Color(AppConstants.Colors.checkStatusColor),Color.blue, Color.black, Color.orange, Color.purple, Color.pink]
    var body: some View {
        VStack {
            RoundedRectangle(cornerRadius: 0)
                .frame(height: 100)
                .phaseAnimator(colorPhase, content: { content, phase in
                    content
                        .overlay(phase)
                        .blur(radius: 150.0)
                }, animation: { _ in .easeInOut(duration: 3) })
        }
        
        
    }
}

#Preview {
    BackgroundColor()
}
