//
//  AdvanceSettingView.swift
//  ActivityCalendar
//
//  Created by oldManny on 10/12/24.
//

import SwiftUI

struct AdvanceSettingView: View  {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedLanguage: String = "English"
    @State private var isBackupEnabled = false
    @State private var isStructuredCloudEnabled = false
    @Bindable var settingModl: SettingViewModel
    var colorScheme: ColorScheme
    @State private var alert: AppAlert?
    var body: some View {
        List {
            dayOfWeek
            language
            reSetApp
        }
        .reusableAlert($alert)
        .listStyle(InsetGroupedListStyle())
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("Advanced")
        .customNavigationBarColor(titleColor: UIColor(settingModl.selectedAccentColor))
        .enableSwipeBack() // ✅ Enable Swipe-to-Go-Back

    }
}

extension AdvanceSettingView {

    private var dayOfWeek: some View {
        Section {

            Menu {
                Button("Sunday") {
                    settingModl.weekStart =  WeekStart.sunday
                    settingModl.saveWeekStart()
                }
                Button("Monday") {
                    settingModl.weekStart =  WeekStart.monday
                    settingModl.saveWeekStart()
                }
            } label: {
                HStack {
                    SettingSectionIconView(
                        iconName: AppConstants.IconNames.calendar,
                        color: settingModl.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingModl
                            .backgroundColor() == .dark ? .white : .black
                    )
                    HStack {
                        MidStringView(title: "First Day of the Week",color: settingModl.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingModl.backgroundColor() == .dark ? .white : .black )
                        MidStringView(
                            title: "- \(settingModl.weekStart.rawValue)",
                            color: settingModl.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingModl
                                .backgroundColor() == .dark ? .white : .black
                        )
                    }
                }
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity,
                alignment: .leading
            )

        } header: {
            Text("Week Start")
        }
    }

    private var language: some View {
        Section {
            Menu {
                Button("English") { selectedLanguage = "English" }
                Button("French") { selectedLanguage = "French" }
                Button("Spanish") { selectedLanguage = "Spanish" }
            } label: {
                HStack {

                    SettingSectionIconView(
                        iconName: AppConstants.IconNames.bubbleExclamationmark,
                        color: settingModl.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingModl
                            .backgroundColor() == .dark ? .white : .black
                    )
                    HStack {
                        MidStringView(title: "Language",color: settingModl.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingModl.backgroundColor() == .dark ? .white : .black )
                        MidStringView(
                            title: "- \(selectedLanguage)",
                            color: settingModl.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingModl
                                .backgroundColor() == .dark ? .white : .black
                        )

                    }
                    .frame(
                        maxWidth: .infinity,
                        maxHeight: .infinity,
                        alignment: .leading
                    )
                }
            }

        } header: {
            Text("Language")
        }
    }


    private var reSetApp: some View {
        Section(header: Text("Reset App"),
                footer: MidStringView(title: "Resetting the app will permanently erase all settings and tasks. This action is irreversible!",color: .gray)
        ) {

            Button {
                alert = AppAlert(title: "Reset App", message: "Are you sure you want to reset the app?. This action is irreversible!", cancelText: "Cancel", actionText: "Reset", action: {
                    Task(priority: .background) {
                        let bgManager = BackgroundManger(modelContainer: modelContext.container)
                        await bgManager.resetData()
                        await settingModl.resetToDefaults()
                    }
                })
            } label: {
                HStack {
                    SettingSectionIconView(
                        iconName: AppConstants.IconNames.trashCan,
                        color: Color(AppConstants.Colors.xmarkStatusColor)
                    )
                    MidStringView(title: "Reset App",color: Color(AppConstants.Colors.xmarkStatusColor))

                }
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity,
                alignment: .leading
            )

        }

    }
}

struct AdvanceSettingView_Previews: PreviewProvider {
    static var previews: some View {
        AdvanceSettingView(settingModl: SettingViewModel(), colorScheme: .light)
    }
}

