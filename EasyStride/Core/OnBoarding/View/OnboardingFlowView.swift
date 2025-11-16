//
//  OnboardingFlowView.swift
//  EasyStride
//
//  Created by Assistant on 11/15/25.
//

import SwiftUI

// MARK: - Onboarding Flow Main View
struct OnboardingFlowView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var currentPage = 0
    @Environment(\.dismiss) private var dismiss
    
    var onComplete: (() -> Void)? = nil
    
    private let totalPages = 5
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.3)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Progress indicator
                HStack(spacing: 8) {
                    ForEach(0..<totalPages, id: \.self) { index in
                        Capsule()
                            .fill(currentPage == index ? Color.white : Color.white.opacity(0.3))
                            .frame(width: currentPage == index ? 30 : 8, height: 8)
                            .animation(.spring(response: 0.3), value: currentPage)
                    }
                }
                .padding(.top, 50)
                .padding(.bottom, 20)
                
                // Page content
                TabView(selection: $currentPage) {
                    OnboardingWelcomePage()
                        .tag(0)
                    
                    OnboardingAddActivityPage()
                        .tag(1)
                    
                    OnboardingCategoryPage()
                        .tag(2)
                    
                    OnboardingStatusPage()
                        .tag(3)
                    
                    OnboardingFinalPage(onGetStarted: {
                        hasCompletedOnboarding = true
                        onComplete?()
                        dismiss()
                    })
                    .tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentPage)
                
                // Navigation buttons
                HStack {
                    if currentPage > 0 {
                        Button {
                            withAnimation {
                                currentPage -= 1
                            }
                        } label: {
                            HStack {
                                Image(systemName: "chevron.left")
                                Text("Back")
                            }
                            .foregroundStyle(.white)
                            .padding()
                        }
                    }
                    
                    Spacer()
                    
                    if currentPage < totalPages - 1 {
                        Button {
                            withAnimation {
                                currentPage += 1
                            }
                        } label: {
                            HStack {
                                Text("Next")
                                Image(systemName: "chevron.right")
                            }
                            .foregroundStyle(.white)
                            .padding()
                            .background(Color.white.opacity(0.2))
                            .clipShape(Capsule())
                        }
                    } else {
                        Button {
                            withAnimation {
                                hasCompletedOnboarding = true
                                onComplete?()
                                dismiss()
                            }
                        } label: {
                            Text("Skip")
                                .foregroundStyle(.white.opacity(0.7))
                                .padding()
                        }
                    }
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 30)
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Welcome Page
struct OnboardingWelcomePage: View {
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // App icon or logo placeholder
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                    .scaleEffect(isAnimating ? 1.0 : 0.8)
                    .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: isAnimating)
                
                Image(systemName: "figure.walk")
                    .font(.system(size: 60))
                    .foregroundStyle(.white)
            }
            .onAppear {
                isAnimating = true
            }
            
            VStack(spacing: 15) {
                Text("Welcome to EasyStride")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                
                Text("Your personal activity tracker")
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
            
            VStack(alignment: .leading, spacing: 15) {
                FeatureBullet(icon: "calendar", text: "Track daily routines and reminders")
                FeatureBullet(icon: "checkmark.circle.fill", text: "Mark your progress easily")
                FeatureBullet(icon: "folder.fill", text: "Organize with custom categories")
                FeatureBullet(icon: "bell.fill", text: "Never miss important activities")
            }
            .padding(.horizontal, 40)
            
            Spacer()
        }
        .padding()
    }
}

// MARK: - Add Activity Page
struct OnboardingAddActivityPage: View {
    @State private var showDemo = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                Spacer()
                    .frame(height: 20)
                
                Text("Adding Activities")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                
                Text("Create three types of activities")
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                
                VStack(spacing: 20) {
                    // Routine
                    ActivityTypeCard(
                        icon: "repeat.circle.fill",
                        color: .green,
                        title: "Routine",
                        description: "Recurring activities that repeat on selected days",
                        example: "Morning workout every Monday, Wednesday, Friday"
                    )
                    
                    // Reminder
                    ActivityTypeCard(
                        icon: "calendar.badge.clock",
                        color: .purple,
                        title: "Reminder",
                        description: "One-time activities with a specific date",
                        example: "Doctor appointment on Friday at 2 PM"
                    )
                    
                    // Spontaneous
                    ActivityTypeCard(
                        icon: "star.fill",
                        color: .yellow,
                        title: "Spontaneous",
                        description: "Unplanned activities you completed today",
                        example: "Went for an evening walk"
                    )
                }
                .padding(.horizontal, 20)
                
                // Demo button
                VStack(spacing: 10) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.white)
                        .scaleEffect(showDemo ? 1.1 : 1.0)
                        .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: showDemo)
                    
                    Text("Tap the + button on the home screen to add new activities")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                }
                .padding(.vertical, 20)
                .onAppear {
                    showDemo = true
                }
                
                Spacer()
            }
        }
    }
}

// MARK: - Category Page
struct OnboardingCategoryPage: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                Spacer()
                    .frame(height: 20)
                
                Text("Organize with Categories")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                Text("Group related activities together")
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                
                // Example categories
                VStack(spacing: 15) {
                    CategoryExampleCard(
                        icon: "heart.fill",
                        color: .red,
                        title: "Health",
                        activities: ["Morning Run", "Vitamins", "Meditation"]
                    )
                    
                    CategoryExampleCard(
                        icon: "briefcase.fill",
                        color: .blue,
                        title: "Work",
                        activities: ["Team Meeting", "Project Review", "Emails"]
                    )
                    
                    CategoryExampleCard(
                        icon: "house.fill",
                        color: .orange,
                        title: "Home",
                        activities: ["Laundry", "Grocery Shopping", "Clean Kitchen"]
                    )
                }
                .padding(.horizontal, 20)
                
                // How to create
                VStack(spacing: 15) {
                    Text("Creating Categories")
                        .font(.headline)
                        .foregroundStyle(.white)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        StepRow(number: 1, text: "Go to Tasks section from settings")
                        StepRow(number: 2, text: "Tap the + button next to Categories")
                        StepRow(number: 3, text: "Choose an icon and color")
                        StepRow(number: 4, text: "Give it a name")
                    }
                    .padding()
                    .background(Color.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 15))
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                
                Spacer()
            }
        }
    }
}

// MARK: - Status Explanation Page
struct OnboardingStatusPage: View {
    @State private var selectedStatus: Status = .none
    @State private var animateIcons = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                Spacer()
                    .frame(height: 20)
                
                Text("Daily Progress Indicators")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                Text("Quick actions to mark your day")
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                
                // Interactive status indicators
                VStack(spacing: 20) {
                    StatusCard(
                        icon: "checkmark.circle.fill",
                        color: Color(AppConstants.Colors.checkStatusColor),
                        title: "All Done",
                        description: "Marks ALL activities as completed for today",
                        isSelected: selectedStatus == .checked
                    )
                    .onTapGesture {
                        withAnimation {
                            selectedStatus = .checked
                        }
                    }
                    
                    StatusCard(
                        icon: "equal.circle.fill",
                        color: Color(AppConstants.Colors.neutralStatusColor),
                        title: "Some Done",
                        description: "Indicates SOME activities were completed",
                        isSelected: selectedStatus == .neutral
                    )
                    .onTapGesture {
                        withAnimation {
                            selectedStatus = .neutral
                        }
                    }
                    
                    StatusCard(
                        icon: "xmark.circle.fill",
                        color: Color(AppConstants.Colors.xmarkStatusColor),
                        title: "None Done",
                        description: "Marks NO activities as completed today",
                        isSelected: selectedStatus == .xmark
                    )
                    .onTapGesture {
                        withAnimation {
                            selectedStatus = .xmark
                        }
                    }
                }
                .padding(.horizontal, 20)
                
                // Visual example
                VStack(spacing: 12) {
                    Text("💡 Pro Tip")
                        .font(.headline)
                        .foregroundStyle(.white)
                    
                    Text("The home screen message changes based on your daily status, giving you motivation and feedback throughout your day!")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                }
                .padding()
                .background(Color.white.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .padding(.horizontal, 20)
                
                Spacer()
            }
        }
    }
}

// MARK: - Final Page
struct OnboardingFinalPage: View {
    let onGetStarted: () -> Void
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Success icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.green, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                    .scaleEffect(isAnimating ? 1.0 : 0.9)
                    .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: isAnimating)
                
                Image(systemName: "checkmark")
                    .font(.system(size: 60, weight: .bold))
                    .foregroundStyle(.white)
            }
            .onAppear {
                isAnimating = true
            }
            
            VStack(spacing: 15) {
                Text("You're All Set!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                
                Text("Ready to start tracking your activities")
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
            
            VStack(alignment: .leading, spacing: 15) {
                QuickTipRow(icon: "plus.circle.fill", text: "Add your first activity")
                QuickTipRow(icon: "folder.badge.plus", text: "Create custom categories")
                QuickTipRow(icon: "checkmark.circle", text: "Mark your daily progress")
                QuickTipRow(icon: "gear", text: "Customize in settings anytime")
            }
            .padding(.horizontal, 40)
            
            Button {
                onGetStarted()
            } label: {
                Text("Get Started")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 15))
            }
            .padding(.horizontal, 40)
            .padding(.top, 20)
            
            Spacer()
        }
        .padding()
    }
}

// MARK: - Supporting Components

struct FeatureBullet: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.white)
                .frame(width: 30)
            
            Text(text)
                .font(.body)
                .foregroundStyle(.white)
            
            Spacer()
        }
    }
}

struct ActivityTypeCard: View {
    let icon: String
    let color: Color
    let title: String
    let description: String
    let example: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title)
                    .foregroundStyle(color)
                
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)
                
                Spacer()
            }
            
            Text(description)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.9))
            
            HStack(spacing: 8) {
                Text("Example:")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
                
                Text(example)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
                    .italic()
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 15))
    }
}

struct CategoryExampleCard: View {
    let icon: String
    let color: Color
    let title: String
    let activities: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(color)
                
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 6) {
                ForEach(activities, id: \.self) { activity in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(color.opacity(0.5))
                            .frame(width: 6, height: 6)
                        
                        Text(activity)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.8))
                    }
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 15))
    }
}

struct StepRow: View {
    let number: Int
    let text: String
    
    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 30, height: 30)
                
                Text("\(number)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
            }
            
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.white)
            
            Spacer()
        }
    }
}

struct StatusCard: View {
    let icon: String
    let color: Color
    let title: String
    let description: String
    let isSelected: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 15) {
                Image(systemName: icon)
                    .font(.largeTitle)
                    .foregroundStyle(color)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.white)
                    
                    Text(description)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(isSelected ? Color.white.opacity(0.2) : Color.white.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 15))
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(isSelected ? color : Color.clear, lineWidth: 2)
        )
        .animation(.spring(response: 0.3), value: isSelected)
    }
}

struct QuickTipRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.green)
                .frame(width: 30)
            
            Text(text)
                .font(.body)
                .foregroundStyle(.white)
            
            Spacer()
        }
    }
}

// MARK: - Preview
#Preview {
    OnboardingFlowView()
}
