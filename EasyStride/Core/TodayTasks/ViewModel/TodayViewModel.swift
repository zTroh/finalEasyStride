//
//  TodayViewModel.swift
//  EasyStride
//
//  Created by Zlanny on 7/22/25.
//

import SwiftUI
@Observable
class TodayViewModel {
    // MARK: - State
    
    var addActivity = false
    var showAlert = false
    var showRequiredText = false
    var showRoutineRequiredText = false
    private var showRCategorySheet = false
    private var showRedoButton = false
    var alert: AppAlert?
    
    
}
