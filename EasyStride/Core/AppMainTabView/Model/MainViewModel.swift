//
//  MainModel.swift
//  EasyStride
//
//  Created by Zlanny on 12/26/24.
//

import SwiftUI
import CoreData
import Observation
import Lottie

@Observable
class MainViewModel {
    var liveActivitySize: Int = 0
    var liveComplatedActivitySize: Int = 0
    var addCheckAnimation:LottiePlaybackMode = .playing(.fromProgress(0, toProgress: 1, loopMode: .playOnce))
    var playConfitte:LottiePlaybackMode = .paused
    init() {
        getUserDefault()
    }
    private func getUserDefault() {
        let userDefaults = UserDefaults.standard
        let currentDate = Date()
        
        // Check if there are saved messages for the current date in UserDefaults.
        if let lastSavedDate = userDefaults.object(forKey: AppConstants.UserDefault.AppStorage.currentDate) as? Date,
           Calendar.current.isDate(lastSavedDate, inSameDayAs: currentDate) {
            liveActivitySize = userDefaults.integer(forKey: "liveActivitySize")
            liveComplatedActivitySize = userDefaults.integer(forKey: "liveComplatedActivitySize")
        } else {
            saveLiveComplatedActivitySize()
            saveLiveActivitySize()
        }
    }
    
    func saveLiveActivitySize() {
        let userDefaults = UserDefaults.standard
        userDefaults.set(liveActivitySize, forKey: "liveActivitySize")
    }
    func saveLiveComplatedActivitySize() {
        let userDefaults = UserDefaults.standard
        userDefaults.set(liveComplatedActivitySize, forKey: "liveComplatedActivitySize")
    }
    
    func incrementLiveActivitySize() {
        liveActivitySize += 1
    }
    func incrementLiveComplatedActivitySize() {
        liveComplatedActivitySize += 1
    }
    
    func decrementLiveActivitySize() {
        liveActivitySize -= 1
    }
    func decrementLiveComplatedActivitySize() {
        liveComplatedActivitySize -= 1
    }
    
    func isActivitiesCompleted() -> Bool {
        liveActivitySize == liveComplatedActivitySize
    }
}

