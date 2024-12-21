//
//  AlertOptionsView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

import SwiftUI

struct AlertOptionsView: View {
    @Binding var selectedAlert: AlertTime
    @State private var alertOptions: [AlertTime] = AlertTime.allCases
    var body: some View {
        NavigationView {
            Menu("no", systemImage: "bell.and.waveform") {
                NavigationLink(destination: AlertPicker(selectedAlert: $selectedAlert, alertOptions: alertOptions)) {
                    HStack {
                        Text("Alert")
                        Spacer()
                        Text(selectedAlert.description)
                            .foregroundColor(.gray)
                    }
                }
            }
        }
        
    }
}

struct AlertPicker: View {
    @Binding var selectedAlert: AlertTime
    var alertOptions: [AlertTime]
    
    var body: some View {
        List {
            ForEach(alertOptions, id: \.self) { alert in
                HStack {
                    Text(alert.description)
                    Spacer()
                    if selectedAlert == alert {
                        Image(systemName: "checkmark")
                            .foregroundColor(.blue)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedAlert = alert
                }
            }
        }
        .navigationTitle("Alert")
    }
}

enum AlertTime: String, CaseIterable {
    case none = "None"
    case atEvent = "At time of event"
    case fiveMinutesBefore = "5 minutes before"
    case tenMinutesBefore = "10 minutes before"
    case fifteenMinutesBefore = "15 minutes before"
    case thirtyMinutesBefore = "30 minutes before"
    case oneHourBefore = "1 hour before"
    case twoHoursBefore = "2 hours before"
    case oneDayBefore = "1 day before"
    case twoDaysBefore = "2 days before"
    case oneWeekBefore = "1 week before"
    
    var description: String {
        return self.rawValue
    }
}
