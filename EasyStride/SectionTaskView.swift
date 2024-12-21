//
//  SectionTaskView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 12/3/24.
//
import SwiftUI

struct SectionTaskView: View {
    @Environment(\.presentationMode) var presentationMode
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 20) {
                // Title
                Text("Tasks")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.horizontal)

                // Grid of NavigationLinks
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 20), count: 2), spacing: 20) {
                    NavigationLink(destination: TodayTasksView()) {
                        TaskButton(icon: "star.fill", iconColor: .yellow, title: "Today")
                    }
                    NavigationLink(destination: ReminderView()) {
                        TaskButton(icon: "calendar", iconColor: .purple, title: "Reminder")
                    }
                    NavigationLink(destination: RepeatedActivityView()) {
                        TaskButton(icon: "arrow.triangle.2.circlepath.doc.on.clipboard", iconColor: .green, title: "Routine")
                    }
                    NavigationLink(destination: DeletedTasksView()) {
                        TaskButton(icon: "trash.fill", iconColor: .red, title: "Deleted")
                    }
                }
                .padding(.horizontal)
                Spacer()
            }
            .background(Color(UIColor.systemGroupedBackground).ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        SubHeaderIconView(iconName: AppConstants.IconNames.exitXmark)
                    }
                }
            }
        }
    }
}

// MARK: - TaskButton Component
struct TaskButton: View {
    var icon: String
    var iconColor: Color
    var title: String

    var body: some View {
        VStack {
            HeaderIconVie(iconName: icon, color: iconColor)
            HeaderTitleVie(title: title, color: .black)
        }
        .frame(maxWidth: .infinity, minHeight: 150)
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Supporting Views for TaskButton
struct HeaderIconVie: View {
    var iconName: String
    var color: Color

    var body: some View {
        Image(systemName: iconName)
            .font(.system(size: 40))
            .foregroundColor(color)
            .padding()
    }
}

struct HeaderTitleVie: View {
    var title: String
    var color: Color

    var body: some View {
        Text(title)
            .font(.headline)
            .foregroundColor(color)
    }
}
fileprivate struct ExiteButton: View {
    @Environment(\.presentationMode) var presentationMode
    var body: some View {
        Button {
            presentationMode.wrappedValue.dismiss()
            print("......gg")
        } label: {
            SubHeaderIconView(iconName: AppConstants.IconNames.exitXmark)
        }
    }
}

#Preview {
    SectionTaskView()
}
