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
                    HStack {
                        SettingSectionIconView(iconName:"arrow.uturn.backward.circle.fill")
                        MidStringView(title: "Redo")
                    }
                    .frame(maxWidth: .infinity)
                }
                .frame(maxWidth: .infinity, maxHeight: AppConstants.Sizes.buttonHeight)
                .padding()
                .background(.green)
                .transition(.move(edge: .trailing).combined(with: .opacity))
                .animation(.easeInOut, value: showRedoButton)
                .cornerRadius(AppConstants.Sizes.cornerRadius)
            }
        }
        .padding()
       
        .onDisappear {
            // Clean up the timer if the view disappears
            timer?.invalidate()
        }
    }
}

//#Preview {
//    RedoButtonView(showRedoButton: .constant(true), timer: .constant(Timer.TimerPublisher(interval: .milliseconds(100), on: .main, schedule: RunLoop.main)){
//        
//    }, redoAction: <#() -> Void#>
//}
