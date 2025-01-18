//
//  RedoButtonView.swift
//  EasyStride
//
//  Created by Zlanny on 1/13/25.
//

import SwiftUI

import SwiftUI

struct RedoButtonView: View {
    @Binding var showRedoButton: Bool  // Controls visibility of the redo button
    @Binding var timer: Timer? // Timer for auto-dismissal
    
    var redoAction: () -> Void // Action to perform on redo button tap

    var body: some View {
        ZStack {
            // Redo Button
            if showRedoButton {
                Button {
                redoAction()
                } label: {
                    HStack(spacing: AppConstants.Spacing.small) {
                        SettingSectionIconView(iconName:"arrow.uturn.backward.circle.fill", color: .white)
                            .background(.black)
                            .clipShape(Circle())
                        MidStringView(title: "Redo")
                    }
                    .padding(.trailing)
                }
                .padding(AppConstants.Spacing.small)
                .background(.green)
                .transition(.move(edge: .trailing).combined(with: .opacity))
                .animation(.easeInOut, value: showRedoButton)
                .clipShape(Capsule())
            }
        }
        .padding()
       
        .onDisappear {
            // Clean up the timer if the view disappears
            timer?.invalidate()
        }
    }
}

#Preview {
    RedoButtonView(showRedoButton: .constant(true), timer: .constant(nil)) {
        
    }
}
