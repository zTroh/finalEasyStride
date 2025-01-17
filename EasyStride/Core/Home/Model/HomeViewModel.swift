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
    var selectedReminder: ReminderDataModel?
    /// Stores the currently selected routine (if any).
    var selectedRoutine: RoutineDataModel?
    
    // MARK: - Convert Day Status to Icon Name
    /// Converts a day status into the corresponding icon name.
    /// - Parameter status: The status to convert (e.g., checked, xmark, or neutral).
    /// - Returns: A string representing the name of the corresponding icon.
    func convert(dayStatus status: Status) -> String {
        switch status {
        case .none: return ""
        case .checked: return AppConstants.IconNames.check
        case .neutral: return AppConstants.IconNames.neutral
        case .xmark: return AppConstants.IconNames.xmark
        }
    }
    
    // MARK: - Reset Selections
    /// Resets the selected reminder and routine to nil.
    func resetSelection() {
        selectedReminder = nil
        selectedRoutine = nil
    }
}
