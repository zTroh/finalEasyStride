//
//  OnboardingView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/28/24.
//

import SwiftUI

// MARK: - OnboardingView
/// A view displaying the onboarding experience, consisting of multiple pages presented in a `TabView`.
struct OnboardingView: View {
    // Tracks whether the user has completed the onboarding process.
    @AppStorage(AppConstants.UserDefault.AppStorage.hasSeenOnboarding) var hasSeenOnboarding: Bool = false

    // Current page index for the TabView.
    @State private var currentPage = 0

    // Binding to toggle the testing state.
    @Binding var testing: Bool

    var body: some View {
        TabView(selection: $currentPage) {
            // Onboarding Page 1
            OnboardingPageView(
                imageName: AppConstants.IconNames.onBoardingHome,
                title: AppConstants.Titles.appName,
                description: AppConstants.AppMessage.appDescription,
                buttonText: "Next",
                color: Color(AppConstants.Colors.checkStatusColor),
                onCompletion: {
                    withAnimation {
                        currentPage = 1 // Navigate to the next page
                    }
                }
            )
            .tag(0)

            // Onboarding Page 2
            OnboardingPageView(
                imageName: AppConstants.IconNames.check,
                title: AppConstants.Titles.checkStatus,
                description: "",
                buttonText: "Continue",
                color: Color(AppConstants.Colors.checkStatusColor),
                onCompletion: {
                    withAnimation {
                        currentPage = 2
                    }
                }
            )
            .tag(1)

            // Onboarding Page 3
            OnboardingPageView(
                imageName: AppConstants.IconNames.xmark,
                title: AppConstants.Titles.xmarkStatus,
                description: "",
                buttonText: "Continue",
                color: Color(AppConstants.Colors.xmarkStatusColor),
                onCompletion: {
                    withAnimation {
                        currentPage = 3
                    }
                }
            )
            .tag(2)

            // Onboarding Page 4
            OnboardingPageView(
                imageName: AppConstants.IconNames.neutral,
                title: AppConstants.Titles.neutralStatus,
                description: "",
                buttonText: "Next",
                color: Color(AppConstants.Colors.neutralStatusColor),
                isLastPage: true,
                onCompletion: {
                    withAnimation {
                        currentPage = 4
                    }
                }
            )
            .tag(3)

            // Final Onboarding Page (Repeated Activity)
            OnBoardingRepeatedActivityView(onCompletion: {
                hasSeenOnboarding = true // Mark onboarding as seen
                testing.toggle() // Exit onboarding
            })
            .tag(4)
        }
        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never)) // Hides default page indicators
        .edgesIgnoringSafeArea(.all) // Extends view to cover the entire screen
        .preferredColorScheme(.dark) // Ensures a consistent dark mode theme
    }
}

#Preview {
    OnboardingView(testing: .constant(true))
}

// MARK: - OnboardingPageView
/// A single page in the onboarding process, displaying an image, title, description, and a button.
struct OnboardingPageView: View {
    // MARK: - Properties
    let imageName: String // The name of the image to display
    let title: String // Title text for the page
    let description: String // Description text for the page
    let buttonText: String // Button text for the page
    let color: Color // Button and image color
    var isLastPage: Bool = false // Indicates if this is the last onboarding page
    var onCompletion: (() -> Void)? = nil // Completion action when the button is pressed

    @State private var isAnimating = false // Tracks animation state for the page

    var body: some View {
        ZStack {
            // Background with animated shapes
            OnBoardingBackgroundView()

            VStack {
                Spacer()

                // Main image for the onboarding page
                ZStack {
                    ScalableImageView(imageName: imageName, baseSize: 150, sizeMultiplier: 2.0, maxSize: 250)
                        .shadow(color: .black, radius: 3, x: -3, y: -3)
                        .shadow(color: .gray, radius: 3, x: 3, y: 3)
                        .foregroundColor(color)
                        .onAppear {
                            isAnimating = true // Start animation on appear
                        }
                        .onDisappear {
                            isAnimating = false // Stop animation on disappear
                        }
                }

                Spacer()

                // Title, description, and button section
                VStack(spacing: 30) {
                    // Title text
                    ScalableTextView(bold: true, text: title, baseFontSize: 30, sizeMultiplier: 2.0, maxFontSize: 35)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    // Description text
                    ScalableTextView(bold: false, text: description, baseFontSize: 25, sizeMultiplier: 1.0, maxFontSize: 30)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    // Navigation button
                    Button(action: {
                        onCompletion?() // Perform the completion action
                    }) {
                        Text(buttonText)
                            .font(.headline)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(color)
                            .foregroundColor(.white)
                            .cornerRadius(AppConstants.Sizes.cornerRadius)
                            .padding(.horizontal)
                    }
                }
                .padding()
                .background(.thinMaterial) // Add a frosted glass effect
                .cornerRadius(AppConstants.Sizes.cornerRadius)
            }
            .padding(.horizontal)
        }
    }
}
