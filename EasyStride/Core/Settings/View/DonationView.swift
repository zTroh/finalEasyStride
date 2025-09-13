import SwiftUI

struct DonationView: View {
    // State variables for the selected donation amount and the optional donation message.
    @State private var selectedAmount: Double = 0.99
    @State private var donationMessage: String = ""

    // ObservedObject to observe changes in the SettingViewModel, particularly for colors.
    var settingModl: SettingViewModel

    // Environment property to access the current color scheme (light/dark mode).
    @Environment(\.colorScheme) private var currentMode

    // Environment property to manage view presentation, used for dismissing the view.
    @Environment(\.presentationMode) private var presentationMode

    var body: some View {
        VStack(spacing: AppConstants.Spacing.large) {
            // Header icon with accent color.
            ScalableImageView(
                imageName: AppConstants.IconNames.handThumbsup,
                baseSize:  80 ,
                sizeMultiplier: 2.0,
                maxSize: 130
            )
            // Informational text for the user.
            SecondaryMessageView(message: "This app is made by zlanny & Doubble. If you like it, we would appreciate it if you could make a donation to keep it going!",color: settingModl.backgroundColor() == .dark ? .white : .black )

            // Donation Options (candy, donut, pizza).
            HStack(spacing: 15) {
                donationOption(icon: "🍬", amount: 0.99)
                donationOption(icon: "🍩", amount: 3.99)
                donationOption(icon: "🍕", amount: 9.99)
            }
            .padding(.vertical)

            // Message input field for optional donation message.
            TextField("Message (optional)", text: $donationMessage)
                .padding()
                .background(Color(UIColor.systemGray6))
                .cornerRadius(AppConstants.Sizes.cornerRadius)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color(UIColor.systemGray4), lineWidth: 1)
                )

            Button {
                triggerVibration(for: .impactOccurred)
                sendDonation()
            } label: {
                    DefaultTextView(title: "Send (\(String(format: "$%.2f", selectedAmount)))")
                
            }
            .customButtonStyle(color: nil, backGroundColor: settingModl.selectedAccentColor)
            Spacer() // Pushes content to the top, leaving space at the bottom.
        }
        .navigationBarTitle("Donation", displayMode: .large)
        .navigationBarBackButtonHidden(true)
        .navigationBarItems(leading: backButton)
        .padding()
    }

    // MARK: - Custom Back Button
    /// Custom back button for the navigation bar, styled with the selected accent color.
    private var backButton: some View {
        Button(action: {
            self.presentationMode.wrappedValue.dismiss()
        }) {
            HStack {
                Image(systemName: "chevron.left")
                Text("Settings")
            }
            .foregroundColor(settingModl.selectedAccentColor) // Custom back button color.
        }
    }

    // MARK: - Donation Option Button
    /// Creates a button for selecting a donation amount, with visual feedback for the selected state.
    /// - Parameters:
    ///   - icon: The emoji representing the donation option.
    ///   - amount: The donation amount in dollars.
    /// - Returns: A button that users can tap to select a donation amount.
    private func donationOption(icon: String, amount: Double) -> some View {
        Button(action: {
            selectedAmount = amount
        }) {
            VStack {
                Text(icon)
                    .font(.largeTitle)
                Text(String(format: "$%.2f", amount))
                    .font(.headline)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(selectedAmount == amount ? Color.blue.opacity(0.2) : Color(UIColor.systemGray6))
            .cornerRadius(AppConstants.Sizes.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: AppConstants.Sizes.cornerRadius)
                    .stroke(selectedAmount == amount ? settingModl.selectedAccentColor : Color.clear, lineWidth: 2)
            )
        }
    }

    // MARK: - Send Donation Action
    /// Handles the donation submission logic.
    private func sendDonation() {
        // Placeholder logic for sending the donation.
        // Integrate with your payment or donation API here.
        print("Donation sent: \(selectedAmount), Message: \(donationMessage)")
        
        // Optionally clear the message field after sending.
        donationMessage = ""
        
        // Optionally, dismiss the view after sending.
        self.presentationMode.wrappedValue.dismiss()
    }
}

struct DonationView_Previews: PreviewProvider {
    static var previews: some View {
        DonationView(settingModl: SettingViewModel())
    }
}
