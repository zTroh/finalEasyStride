//
//  CreateLottieView.swift
//  EasyStride
//
//  Created by Zlanny on 1/25/25.
//

import SwiftUI
import Lottie

struct CreateLottieView: View {
   @Binding var playConfitte:LottiePlaybackMode
   var body: some View {
       LottieView(animation: .named(AppConstants.LottieAnimation.confetti))
           .configure { lottieView in
               lottieView.contentMode = .scaleAspectFill // Use a compatible content mode
           }
           .playbackMode(playConfitte)
           .animationDidFinish { _ in
               DispatchQueue.main.async {
                   playConfitte = .paused
               }
           }
           .allowsHitTesting(false) // Prevents user interaction
   }
}

#Preview {
    CreateLottieView(playConfitte: .constant(.paused(at: .currentFrame)))
}
