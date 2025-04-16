//
//  HomeViewModel.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/20/24.
//

import SwiftUI
import CoreData
import Observation

// MARK: - HomeViewModel
/// A view model responsible for managing the state and behavior of the home view in the EasyStride app.
@Observable class HomeViewModel {
    // MARK: - Properties
    /// Stores the currently selected reminder (if any).
    var selectedActivity: ActivityTaskModel?

    // MARK: - Reset Selections
    /// Resets the selected reminder and routine to nil.
    func resetSelection() {
        selectedActivity = nil
    }
}
