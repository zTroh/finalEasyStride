//
//  QuickReferenceSheet.swift
//  EasyStride
//
//  Created by Assistant on 11/15/25.
//

import SwiftUI

/// A compact reference sheet showing key app concepts
/// Can be accessed from a help button anywhere in the app
struct QuickReferenceSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 25) {
                    // Status Symbols
                    ReferenceSection(title: "Daily Status Symbols") {
                        VStack(spacing: 12) {
                            ReferenceRow(
                                icon: "checkmark.circle.fill",
                                color: Color(AppConstants.Colors.checkStatusColor),
                                title: "All Done",
                                description: "All activities completed"
                            )
                            
                            ReferenceRow(
                                icon: "equal.circle.fill",
                                color: Color(AppConstants.Colors.neutralStatusColor),
                                title: "Some Done",
                                description: "Partial completion"
                            )
                            
                            ReferenceRow(
                                icon: "xmark.circle.fill",
                                color: Color(AppConstants.Colors.xmarkStatusColor),
                                title: "None Done",
                                description: "No activities completed"
                            )
                        }
                    }
                    
                    // Activity Types
                    ReferenceSection(title: "Activity Types") {
                        VStack(spacing: 12) {
                            ReferenceRow(
                                icon: "repeat.circle.fill",
                                color: .green,
                                title: "Routine",
                                description: "Recurring on selected days"
                            )
                            
                            ReferenceRow(
                                icon: "calendar.badge.clock",
                                color: .purple,
                                title: "Reminder",
                                description: "One-time with specific date"
                            )
                            
                            ReferenceRow(
                                icon: "star.fill",
                                color: .yellow,
                                title: "Spontaneous",
                                description: "Unplanned, completed today"
                            )
                        }
                    }
                    
                    // Quick Actions
                    ReferenceSection(title: "Quick Actions") {
                        VStack(alignment: .leading, spacing: 10) {
                            QuickActionTip(icon: "plus.circle.fill", text: "Tap + to add new activity")
                            QuickActionTip(icon: "folder.badge.plus", text: "Create categories to organize")
                            QuickActionTip(icon: "square.and.pencil", text: "Swipe left to edit/delete")
                            QuickActionTip(icon: "checkmark.square", text: "Tap activity to mark complete")
                        }
                    }
                    
                    // Help Options
                    VStack(spacing: 12) {
                        NavigationLink {
                            OnboardingFlowView()
                        } label: {
                            HStack {
                                Image(systemName: "play.circle.fill")
                                    .foregroundStyle(.blue)
                                Text("Watch Full Tutorial")
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                        
                        NavigationLink {
                            HelpGuideView()
                        } label: {
                            HStack {
                                Image(systemName: "book.circle.fill")
                                    .foregroundStyle(.green)
                                Text("Open Help Guide")
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal)
                }
                .padding()
            }
            .navigationTitle("Quick Reference")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct ReferenceSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.primary)
                .padding(.horizontal)
            
            VStack(spacing: 0) {
                content
            }
            .padding()
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .padding(.horizontal)
        }
    }
}

struct ReferenceRow: View {
    let icon: String
    let color: Color
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
        }
    }
}

struct QuickActionTip: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(.blue)
                .frame(width: 24)
            
            Text(text)
                .font(.caption)
                .foregroundStyle(.primary)
            
            Spacer()
        }
    }
}

// MARK: - Floating Help Button
/// A floating help button that can be added to any view
struct FloatingHelpButton: View {
    @State private var showQuickReference = false
    let color: Color
    
    var body: some View {
        Button {
            showQuickReference = true
        } label: {
            ZStack {
                Circle()
                    .fill(color)
                    .frame(width: 56, height: 56)
                    .shadow(radius: 4)
                
                Image(systemName: "questionmark")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
            }
        }
        .sheet(isPresented: $showQuickReference) {
            QuickReferenceSheet()
        }
    }
}

// MARK: - View Extension for Easy Integration
extension View {
    /// Adds a floating help button to any view
    func floatingHelp(color: Color = .blue, alignment: Alignment = .bottomTrailing) -> some View {
        self.overlay(alignment: alignment) {
            FloatingHelpButton(color: color)
                .padding()
        }
    }
}

// MARK: - Previews
#Preview("Quick Reference") {
    QuickReferenceSheet()
}

#Preview("Floating Button") {
    ZStack {
        Color.gray.opacity(0.2)
        
        Text("Your View Content")
            .font(.title)
    }
    .floatingHelp()
    .ignoresSafeArea()
}
