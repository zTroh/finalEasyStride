import SwiftUI
import UserNotifications
struct OnboardingViewText: View {
    @AppStorage(AppConstants.UserDefault.AppStorage.hasSeenOnboarding) var hasSeenOnboarding: Bool = false
    @AppStorage("notificationsEnabled") private var notificationsEnabled = false
    @Binding var testing: Bool
    @State private var cardStack: [Int] = [0, 1, 2]
    @State private var useDarkMode = false
    @State private var dragOffset: CGSize = .zero
    @State private var shouldNudge = true
    
    let lightImages = ["onboarding_light_1", "onboarding_light_2", "onboarding_light_3"]
    let darkImages = ["onboarding_dark_1", "onboarding_dark_2", "onboarding_dark_3"]

    let descriptions = [
        "Track your activities with ease and stay organized every day.",
        "Stay on top of your goals with smart routines and reminders.",
        "Visualize your progress and celebrate your wins!"
    ]

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                (useDarkMode ? Color.black : Color.white)
                    .ignoresSafeArea()

                VStack {
                    HeaderTextView(title: "EasyStride")
                    ZStack {
                        let images = useDarkMode ? darkImages : lightImages

                        // Reverse the stack so the top card is drawn last (on top)
                        ForEach(cardStack.prefix(3).reversed(), id: \.self) { index in
                            let cardIndex = index
                            let isTop = index == cardStack.first

                            VStack {
                                Image(images[cardIndex])
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geometry.size.width * 0.75)
                                    .cornerRadius(20)
                                    .shadow(radius: 5)
                                    .offset(
                                        x: isTop
                                            ? dragOffset.width
                                            : CGFloat((cardStack.firstIndex(of: index) ?? 0) * 20),
                                        y: 0
                                    )
                                    .scaleEffect(isTop ? 1 : 0.95)
                                    .zIndex(Double(isTop ? 3 : 2))
                                    .animation(.easeInOut(duration: 0.3), value: dragOffset)
                            }
                        }
                    }

                    
                    // Description below top card
                    HeaderTextView(title: descriptions[cardStack.first ?? 0])
                        .multilineTextAlignment(.center)
                        .padding()
                    Spacer()
                    HStack {
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                useDarkMode.toggle()
                            }
                        }) {
                            ZStack {
                                // Capsule background track
                                RoundedRectangle(cornerRadius: 40)
                                    .fill(Color.gray.opacity(0.2))
                                    .frame(width: 100, height: 50)

                                // Moving switch circle with icon
                                HStack {
                                    if useDarkMode { Spacer() }
                                    Circle()
                                        .fill(useDarkMode ? Color.white.opacity(0.15) : Color.white)
                                        .shadow(radius: 2)
                                        .overlay(
                                            Image(systemName: useDarkMode ? "moon.fill" : "sun.max.fill")
                                                .foregroundColor(useDarkMode ? .white : .yellow)
                                                .font(.system(size: 18, weight: .bold))
                                        )
                                        .frame(width: 40, height: 40)
                                        .padding(.horizontal, 5)
                                    if !useDarkMode { Spacer() }
                                }
                                .frame(width: 100, height: 50)
                                .animation(.easeInOut(duration: 0.3), value: useDarkMode)
                            }
                        }
                        Spacer()
                        Button {
                            Task {
                                await requestNotificationPermission()
                                hasSeenOnboarding = true 
                            }
                        } label: {
                            DefaultTextView(title: "Next", color: useDarkMode ? .white : .black)
                                .frame(maxWidth: .infinity)
                        }
                        .customButtonStyle(color: .black, backGroundColor: Color.gray.opacity(0.2))
                        .frame(width: geometry.size.width / 2)

                    }
                    .padding()
                }
            }
            
            .gesture(
                DragGesture()
                    .onChanged { value in
                        if value.translation.width < 0 {
                            dragOffset = value.translation
                        }
                    }
                    .onEnded { value in
                        if value.translation.width < -50 {
                            withAnimation {
                                dragOffset = CGSize(width: -geometry.size.width, height: 0)
                            }

                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                                let first = cardStack.removeFirst()
                                cardStack.append(first)
                                dragOffset = .zero
                            }
                        } else {
                            withAnimation {
                                dragOffset = .zero
                            }
                        }
                    }
            )
            .onAppear {
                startRepeatingNudge()
            }
        }
    }

    /// Starts the repeating swipe hint animation
    private func startRepeatingNudge() {
        Timer.scheduledTimer(withTimeInterval: 3.5, repeats: true) { _ in
            if dragOffset == .zero {
                withAnimation(.easeInOut(duration: 0.4)) {
                    dragOffset = CGSize(width: -20, height: 0)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        dragOffset = .zero
                    }
                }
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            withAnimation(.easeInOut(duration: 0.4)) {
                useDarkMode.toggle()
            }
        }
    }
    /// Asks the user for notification permission using async/await
    private func requestNotificationPermission() async {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
            print(granted ? "✅ Notifications allowed" : "🚫 Notifications denied")
            
            if granted {
                // 🛠 Dispatch to main thread explicitly
                await MainActor.run {
                    notificationsEnabled = true
                }
            }
        } catch {
            print("❌ Error requesting notifications: \(error)")
        }
    }

}

#Preview {
    OnboardingViewText(testing: .constant(true))
}

extension UNUserNotificationCenter {
    func requestAuthorization(options: UNAuthorizationOptions) async throws -> Bool {
        try await withCheckedThrowingContinuation { continuation in
            self.requestAuthorization(options: options) { granted, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: granted)
                }
            }
        }
    }
}

extension Calendar {
    func combine(date: Date, with time: Date) -> Date? {
        let dateComponents = self.dateComponents([.year, .month, .day], from: date)
        let timeComponents = self.dateComponents([.hour, .minute, .second], from: time)
        
        var combinedComponents = DateComponents()
        combinedComponents.year = dateComponents.year
        combinedComponents.month = dateComponents.month
        combinedComponents.day = dateComponents.day
        combinedComponents.hour = timeComponents.hour
        combinedComponents.minute = timeComponents.minute
        combinedComponents.second = timeComponents.second
        
        return self.date(from: combinedComponents)
    }
}
