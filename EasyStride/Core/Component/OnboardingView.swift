//
//  OnboardingView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/28/24.
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage(AppConstants.UserDefault.AppStorage.hasSeenOnboarding) var hasSeenOnboarding: Bool = false
    @State private var currentPage = 0
    @Binding var testing: Bool
    var body: some View {
        TabView(selection: $currentPage) {
            // Onboarding pages with different content
            OnboardingPageView(
                imageName: AppConstants.IconNames.onBoardingHome,
                title: AppConstants.Titles.appName,
                description:AppConstants.AppMessage.appDescription,
                buttonText: "Next",
                color: Color(AppConstants.Colors.checkStatusColor),
                onCompletion: {
                    withAnimation {
                        currentPage = 1
                    }
                }
            )
            .tag(0)
            
            OnboardingPageView(
                imageName: AppConstants.IconNames.check,
                title:  AppConstants.Titles.checkStatus,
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
            
            OnboardingPageView(
                imageName: AppConstants.IconNames.neutral,
                title: AppConstants.Titles.neutralStatus,
                description: "",
                buttonText: "Next",
                color: Color(AppConstants.Colors.neutralStatusColor),
                isLastPage: true,
                onCompletion: {
//                    hasSeenOnboarding = true
//                    testing.toggle()
                    withAnimation {
                        currentPage = 4
                    }
                }
            )
            .tag(3)
            OnBoardingRepeatedActivityView(onCompletion: {
                hasSeenOnboarding = true
                testing.toggle()
            })
                .tag(4)
        }
        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
        .edgesIgnoringSafeArea(.all)
        .preferredColorScheme(.dark)
        
    }
}

#Preview {
    OnboardingView(testing: .constant(true))
}


// MARK: - OnboardingPageView
/// A single page in the onboarding process, showing an image, title, description, and a button.
struct OnboardingPageView: View {
    let imageName: String
    let title: String
    let description: String
    let buttonText: String
    let color: Color
    var isLastPage: Bool = false
    var onCompletion: (() -> Void)? = nil
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            OnBoardingBackgroundView()
            VStack {
                Spacer()
                ZStack {
                    ScalableImageView(imageName: imageName, baseSize: 150, sizeMultiplier: 2.0, maxSize: 250)
                        .shadow(color: .black, radius: 3, x: -3, y: -3)
                        .shadow(color: .gray, radius: 3, x: 3, y: 3)
                        .foregroundColor(color)
                        .onAppear {
                            isAnimating = true
                        }
                        .onDisappear{
                            isAnimating = false
                        }
                }
                Spacer()
                
                VStack(spacing: 30) {
                    ScalableTextView(bold: true, text: title, baseFontSize: 30, sizeMultiplier: 2.0, maxFontSize: 35)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    ScalableTextView(bold: false, text: description, baseFontSize: 25, sizeMultiplier: 1.0, maxFontSize: 30)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    Button(action: {
                        onCompletion?()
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
                .background(.thinMaterial)
                .cornerRadius(AppConstants.Sizes.cornerRadius)
            }
            .padding(.horizontal)
            
        }
    }
}
