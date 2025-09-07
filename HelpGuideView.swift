//
//  HelpGuideView.swift
//  EasyStride
//
//  Created by Zlanny on 9/7/25.
//

import SwiftUI

// MARK: - Semantic Colors (replace with asset catalog if you have brand colors)
private let routineColor      = Color.green      // Routine
private let reminderColor     = Color.purple     // Reminder
private let spontaneousColor  = Color.yellow     // Spontaneous (same-day completed)

// MARK: - Entry Point
struct HelpGuideView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            TabView {
                HelpHomePage()
                HelpWeeklyPage()
                HelpTasksPage()
                HelpNotificationsPage()
            }
            .padding(.horizontal)
            .tabViewStyle(.page(indexDisplayMode: .automatic))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            .navigationTitle("Help & Guide")
            .navigationBarTitleDisplayMode(.inline)

        }
    }
}

// MARK: - Shared Building Blocks

/// A bordered, rounded rectangular card for tidy "help panel" sections.
private struct HelpCard<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)

            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(.background)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(.quaternary, lineWidth: 1)
        )
        .shadow(radius: 0.5, y: 0.5)
        .padding(.horizontal)
        .padding(.vertical, 6)
    }
}

/// A tiny colored dot + text, useful for activity type legends.
private struct LegendRow: View {
    let color: Color
    let text: LocalizedStringKey

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(color)
                .frame(width: 12, height: 12)
                .overlay(Circle().stroke(.secondary.opacity(0.2), lineWidth: 0.5))
                .accessibilityHidden(true)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.primary)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 2)
    }
}

/// An SF Symbol with a concise caption.
private struct IconCaptionRow: View {
    let systemName: String
    let title: LocalizedStringKey
    let detail: LocalizedStringKey
    let color: Color

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: systemName)
                .font(.title3.weight(.semibold))
                .frame(width: 28)
                .foregroundStyle(color)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.subheadline.weight(.semibold))
                Text(detail).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
    }
}

/// A little badge header used at the very top of each page.
private struct PageHeader: View {
    let text: LocalizedStringKey
    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .textCase(.uppercase)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule(style: .continuous)
                    .fill(.ultraThinMaterial)
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(.quaternary, lineWidth: 1)
            )
            .padding(.top, 8)
            .padding(.bottom, 4)
            .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Pages

private struct HelpHomePage: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                PageHeader(text: "Home")

                HelpCard(title: "What you see on Home") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("The Home screen shows a **message** that adapts to your daily progress:")
                        VStack(alignment: .leading, spacing: 6) {
                            bullet("**No activities completed** yet → a nudge to get started.")
                            bullet("**Some activities completed** → encouragement to keep going.")
                            bullet("**All activities completed** → a celebratory message.")
                        }
                        Divider().padding(.vertical, 4)
                        Text("Use **Quick Actions** at the top:")
                        VStack(alignment: .leading, spacing: 6) {
                            bullet("**Checkmark**: marks **all** activities as completed for today.")
                            bullet("**X**: marks **none** completed for today.")
                            bullet("**Equal**: indicates **some** completed (no auto-selection).")
                        }
                    }
                }

                HelpCard(title: "Activity types (color on the left)") {
                    VStack(alignment: .leading, spacing: 8) {
                        LegendRow(color: routineColor,     text: "Green = Routine (recurring)")
                        LegendRow(color: reminderColor,    text: "Purple = Reminder (one-off)")
                        LegendRow(color: spontaneousColor, text: "Yellow = Spontaneous (completed today)")
                    }
                }
                HelpTip("You can change your progress at any time — the message will update automatically.")
                HelpQuickActionsPage()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        
    }
}

private struct HelpWeeklyPage: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                PageHeader(text: "Weekly View")
                HelpCard(title: "What the lines mean on each date") {
                    VStack(alignment: .leading, spacing: 8) {
                        LegendRow(color: routineColor,  text: "Solid green line = routine")
                        LegendRow(color: reminderColor, text: "Purple line = reminder")
                        HStack(spacing: 10) {
                            Circle().fill(LinearGradient(colors: [routineColor, reminderColor], startPoint: .leading, endPoint: .trailing))
                                .frame(width: 12, height: 12)
                                .overlay(Circle().stroke(.secondary.opacity(0.2), lineWidth: 0.5))
                                .accessibilityHidden(true)
                            Text("Green + purple = both")
                                .font(.subheadline)
                            Spacer(minLength: 0)
                        }
                    }
                }

                HelpCard(title: "Two modes") {
                    VStack(alignment: .leading, spacing: 8) {
                        bullet("**Automatic**: shows **3 days at a time** and advances through the week.")
                        bullet("**Full Week**: shows **all 7 days** in one static view.")
                    }
                }

                HelpTip("In Automatic mode, the view advances by **three days** per step for a clearer glance at the week.")
                HelpMonthlyPage()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct HelpMonthlyPage: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                PageHeader(text: "Monthly View")

                HelpCard(title: "Full month at a glance") {
                    VStack(alignment: .leading, spacing: 8) {
                        bullet("Shows the **entire month**.")
                        bullet("Small indicators under each date:")
                    }
                }

                HelpCard(title: "Bottom sheet (monthly details)") {
                    VStack(alignment: .leading, spacing: 8) {
                        bullet("Drag up to see **all completed activities** for the month.")
                        bullet("**Tap a date** to filter the sheet to that day’s activities.")
                        bullet("**Double-tap the date** to go back to the **full month** summary.")
                    }
                }

                HelpTip("Use the bottom sheet to review what you accomplished — or to zoom into a specific day.")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
// NEW: Tasks & Today page
private struct HelpTasksPage: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                PageHeader(text: "Tasks & Today")

                HelpCard(title: "What is TodayTasks?") {
                    VStack(alignment: .leading, spacing: 8) {
                        bullet("**TodayTasks** shows **all activities that are active today**.")
                        bullet("An activity appears here if its **start date is today** (or it otherwise becomes active **today**).")
                        bullet("Items starting **later today** still count as today and will appear.")
                    }
                }

                HelpCard(title: "Creating new items while in TodayTasks") {
                    VStack(alignment: .leading, spacing: 8) {
                        bullet("**New Reminder** with a date/time on **today** → **appears** in TodayTasks.")
                        bullet("**New Routine** whose **start date is not today** → **does not appear** in TodayTasks until that start date arrives.")
                        bullet("Editing a task’s start date **to today** will move it into TodayTasks.")
                    }
                }

                HelpCard(title: "What will NOT show in TodayTasks") {
                    VStack(alignment: .leading, spacing: 8) {
                        bullet("Activities that **start in the future** (not today).")
                        bullet("Activities that **started in the past** and are not active **today** by your app’s rules.")
                    }
                }

                HelpTip("Think of TodayTasks as your **daily focus list**: only what’s actionable **today** appears here.")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}


private struct HelpNotificationsPage: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                PageHeader(text: "Notifications")

                HelpCard(title: "When notifications appear") {
                    VStack(alignment: .leading, spacing: 8) {
                        bullet("Notifications are delivered **on the scheduled date** of each activity you set.")
                        bullet("If an activity has no date, it won’t trigger a notification.")
                    }
                }

                HelpTip("You can adjust your system-level notification settings in iOS Settings → Notifications.")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct HelpLegendPage: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                PageHeader(text: "Activity Types")

                HelpCard(title: "Color meanings") {
                    VStack(alignment: .leading, spacing: 8) {
                        LegendRow(color: routineColor,     text: "Green = Routine (recurring)")
                        LegendRow(color: reminderColor,    text: "Purple = Reminder (one-off)")
                        LegendRow(color: spontaneousColor, text: "Yellow = Spontaneous (completed today)")
                    }
                }

                HelpTip("You’ll see these colors beside activities and as small indicators on calendar dates.")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct HelpQuickActionsPage: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                PageHeader(text: "Quick Actions")

                HelpCard(title: "Home screen buttons") {
                    VStack(alignment: .leading, spacing: 8) {
                        IconCaptionRow(
                            systemName: "checkmark.circle.fill",
                            title: "Checkmark — All done",
                            detail: "Marks **every** activity as completed for today.",
                            color: Color(
                                AppConstants
                                    .Colors.checkStatusColor)
                        )
                        IconCaptionRow(
                            systemName: "xmark.circle.fill",
                            title: "X — None done",
                            detail: "Marks **no** activities as completed for today.", color: Color(
                                AppConstants
                                    .Colors.xmarkStatusColor)
                        )
                        IconCaptionRow(
                            systemName: "equal.circle.fill",
                            title: "Equal — Some done",
                            detail: "Indicates **partial** completion (doesn’t auto-select which activities).", color: Color(
                                AppConstants
                                    .Colors.neutralStatusColor)
                        )
                    }
                }

                HelpTip("Changed your mind? You can update your daily status at any time.")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Small Helpers

@ViewBuilder
private func bullet(_ text: LocalizedStringKey) -> some View {
    HStack(alignment: .firstTextBaseline, spacing: 10) {
        Text("•").bold().accessibilityHidden(true)
        Text(text)
    }
    .font(.subheadline)
}

private struct HelpTip: View {
    let text: LocalizedStringKey
    init(_ text: LocalizedStringKey) { self.text = text }
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "lightbulb")
                .font(.headline)
                .accessibilityHidden(true)
            Text(text).font(.subheadline).foregroundStyle(.secondary)
            Spacer(minLength: 0)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}

// MARK: - Preview

#Preview {
    HelpGuideView()
}
