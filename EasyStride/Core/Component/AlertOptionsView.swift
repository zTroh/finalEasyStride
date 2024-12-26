//
//  AlertOptionsView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

import SwiftUI

// MARK: - Main Alert Options View
/// A view that allows users to select an alert time from a menu and navigate to a detailed alert picker.
struct AlertOptionsView: View {
    @Binding var selectedAlert: AlertTime // Binding to the selected alert time
    @State private var alertOptions: [AlertTime] = AlertTime.allCases // List of all available alert options
    
    var body: some View {
        NavigationView { // Provides a navigation container for managing navigation links
            Menu("no", systemImage: "bell.and.waveform") { // Creates a menu button
                NavigationLink(destination: AlertPicker(selectedAlert: $selectedAlert, alertOptions: alertOptions)) {
                    // Navigation link to the detailed alert picker view
                    HStack {
                        Text("Alert") // Label for the alert option
                        Spacer() // Pushes the text to the left
                        Text(selectedAlert.description) // Displays the currently selected alert
                            .foregroundColor(.gray) // Styles the text in gray
                    }
                }
            }
        }
    }
}

// MARK: - Alert Picker View
/// A view that displays a list of alert options for the user to select from.
struct AlertPicker: View {
    @Binding var selectedAlert: AlertTime // Binding to the selected alert time
    var alertOptions: [AlertTime] // List of all available alert options
    
    var body: some View {
        List { // Displays a scrollable list of alert options
            ForEach(alertOptions, id: \.self) { alert in // Loops through all alert options
                HStack {
                    Text(alert.description) // Displays the description of the alert option
                    Spacer() // Pushes the checkmark (if any) to the right
                    if selectedAlert == alert { // Adds a checkmark if the alert is currently selected
                        Image(systemName: "checkmark")
                            .foregroundColor(.blue)
                    }
                }
                .contentShape(Rectangle()) // Makes the entire row tappable
                .onTapGesture {
                    selectedAlert = alert // Updates the selected alert when tapped
                }
            }
        }
        .navigationTitle("Alert") // Sets the navigation bar title for the picker view
    }
}

// MARK: - AlertTime Enum
/// Enum representing different alert times for events.
enum AlertTime: String, CaseIterable {
    case none = "None" // No alert
    case atEvent = "At time of event" // Alert at the exact time of the event
    case fiveMinutesBefore = "5 minutes before" // Alert 5 minutes before the event
    case tenMinutesBefore = "10 minutes before" // Alert 10 minutes before the event
    case fifteenMinutesBefore = "15 minutes before" // Alert 15 minutes before the event
    case thirtyMinutesBefore = "30 minutes before" // Alert 30 minutes before the event
    case oneHourBefore = "1 hour before" // Alert 1 hour before the event
    case twoHoursBefore = "2 hours before" // Alert 2 hours before the event
    case oneDayBefore = "1 day before" // Alert 1 day before the event
    case twoDaysBefore = "2 days before" // Alert 2 days before the event
    case oneWeekBefore = "1 week before" // Alert 1 week before the event
    
    /// Returns the raw value of the enum as a description.
    var description: String {
        return self.rawValue
    }
}

