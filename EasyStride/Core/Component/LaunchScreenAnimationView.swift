//
//  LaunchScreenAnimationView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/14/24.
//

import SwiftUI

struct LaunchScreenAnimationView: View {
    let colors: [Color] = [.green, .green, .green, .green, .black, .black, .black, .black, .black, .black] // Colors for each character
    @Binding var viewVisible: Bool
    let word = AppConstants.Titles.appName
    @State private var animationTriggers: [Bool] = Array(repeating: false, count: 10) // Track animation per character
    var body: some View {
        ZStack() {
            Image(.easyStride)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            HStack(spacing: 0) {
                ForEach(0..<word.count, id: \.self) { index in
                    let letter = String(word[word.index(word.startIndex, offsetBy: index)])
                    Text(letter)
                        .font(.system(size: 60, weight: .bold))
                        .foregroundStyle(colors[index]) // Assign color based on the index
                        .offset(x: animationTriggers[index] ? 0 : CGFloat.random(in: -200...200),
                                y: animationTriggers[index] ? 0 : CGFloat.random(in: -200...200))
                        .opacity(animationTriggers[index] ? 1 : 0)
                        .animation(.easeInOut(duration: 1).delay(Double(index) * 0.1), value: animationTriggers[index])
                }
            }
                            .offset(y: 110)
            .onAppear {
                startAnimation()
        }
        }
        .frame(maxWidth: .infinity,maxHeight: .infinity)
        .background(.white)
        .edgesIgnoringSafeArea(.all)
    }
    // MARK: - Helper Methods
    private func startAnimation() {
        // Trigger animations for each letter with a slight delay
        for index in 0..<word.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + (Double(index) * 0.1)) {
                animationTriggers[index] = true
            }
        }
        
        // Make the view disappear after all animations complete
        let totalAnimationDuration = Double(word.count) * 0.1 + 2 // Total animation time
        DispatchQueue.main.asyncAfter(deadline: .now() + totalAnimationDuration) {
                viewVisible = false // Fade out the view after the animation completes
            
        }
    }

}
#Preview {
    LaunchScreenAnimationView(viewVisible: .constant(true))
}
