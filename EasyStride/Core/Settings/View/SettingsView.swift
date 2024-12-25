//
//  SettingsView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/21/24.
//

import SwiftUI
import Lottie

struct SettingsView: View {
    @State var playbackMode:LottiePlaybackMode = .paused
    var body: some View {

            //        ContentUnavailableView("Settings", systemImage: AppConstants.IconNames.settings, description: Text("Cooming soon!"))
            // Displaying a Lottie animation from the local StarAnimation.json file
            LottieView(animation: .named("CheckMark.json"))
            .configure({ LottieAnimationView in
                LottieAnimationView.contentMode = .scaleToFill
            })
            .looping()
            .allowsHitTesting(false)

    }
}

#Preview {
    SettingsView()
}
