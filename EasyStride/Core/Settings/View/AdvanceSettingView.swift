//
//  AdvanceSettingView.swift
//  ActivityCalendar
//
//  Created by oldManny on 10/12/24.
//

import SwiftUI

struct AdvanceSettingView: View  {
    @State private var firstDayOfWeek: String = "Sunday"
    @State private var selectedLanguage: String = "English"
    @State private var isBackupEnabled = false
    @State private var isStructuredCloudEnabled = false
    @Bindable var settingModl: SettingViewModel
    var body: some View {
            Form {
                // First Day of the Week Section
                Section {
                    HStack {
                        Label("First Day of the Week", systemImage: "calendar")
                        Spacer()
                        Menu(firstDayOfWeek) {
                            Button("Sunday") { firstDayOfWeek = "Sunday" }
                            Button("Monday") { firstDayOfWeek = "Monday" }
                        }
                    }
                }
                
                // Language Section
                Section {
                    HStack {
                        Label("Language", systemImage: "bubble.left.and.bubble.right")
                        Spacer()
                        NavigationLink(destination: LanguageSettingsView(selectedLanguage: $selectedLanguage)) {
                            Text(selectedLanguage)
                        }
                    }
                    Text("You can change the app language in the system settings.")
                        .font(.footnote)
                        .foregroundColor(.gray)
                }
                
                // Backup Section
                Section(header: Text("Automatic Backup")) {
                    HStack {
                        Label("Backup", systemImage: "externaldrive")
                        Spacer()
                        NavigationLink(destination: BackupSettingsView()) {
                            Text("Back up your tasks to iCloud for easy recovery.")
                                .font(.footnote)
                                .foregroundColor(.gray)
                        }
                    }
                }
                
                // Experimental Features Section
                Section(header: Text("Experimental Features")) {
                    HStack {
                        Label("Structured Cloud", systemImage: "cloud")
                        Spacer()
                        Toggle(isOn: $isStructuredCloudEnabled) {
                            Text("Off")
                                .foregroundColor(.gray)
                        }
                    }
                    Text("Get a sneak peek at new features. Use at your own risk.")
                        .font(.footnote)
                        .foregroundColor(.gray)
                }
                
                // Reset App Section
                Section {
                    Button(action: {
                        // Handle app reset logic here
                    }) {
                        HStack {
                            Label("Reset App", systemImage: "trash")
                                .foregroundColor(.red)
                            Spacer()
                        }
                    }
                    Text("Resetting the app will permanently erase all settings and tasks. This action is irreversible!")
                        .font(.footnote)
                        .foregroundColor(.gray)
                }
            }
            .padding(.top)
            .navigationTitle("Advanced")
            .customNavigationBarColor(titleColor: UIColor(settingModl.selectedAccentColor))
    }
}


struct AdvanceSettingView_Previews: PreviewProvider {
    static var previews: some View {
        AdvanceSettingView(settingModl: SettingViewModel())
    }
}


struct LanguageSettingsView: View {
    @Binding var selectedLanguage: String
    
    var body: some View {
        List {
            Button("English") {
                selectedLanguage = "English"
            }
            Button("French") {
                selectedLanguage = "French"
            }
        }
        .navigationTitle("Select Language")
    }
}

struct BackupSettingsView: View {
    var body: some View {
        Text("Backup Settings")
            .navigationTitle("Backup")
    }
}
