import SwiftUI

struct FeedbackView: View {
    // State variable to hold the user's feedback input.
    @State private var feedbackText: String = ""
    
    // ObservedObject to observe changes in the SettingViewModel, particularly for colors.
    var settingModl: SettingViewModel
    
    // Environment property to access the current color scheme (light/dark mode).
    @Environment(\.colorScheme) private var currentMode
    
    // Environment property to manage view presentation, used for dismissing the view.
    @Environment(\.presentationMode) private var presentationMode
    
    var body: some View {
        VStack(spacing: AppConstants.Spacing.large) {
            ContentUnavailableView("Thank for your patience!",
                                                 systemImage: "hand.raised.fill",
                                                 description: Text("Coming soon...")
                          )
//            ScalableImageView(
//                imageName: AppConstants.IconNames.handThumbsup,
//                baseSize:  80 ,
//                sizeMultiplier: 2.0,
//                maxSize: 130
//            )
//            // Informational text for the user.
//            SecondaryMessageView(message: "We read all feedback you submit carefully, but we are unable to respond to every single one.",color: settingModl.backgroundColor() == .dark ? .white : .black)
//            
//            VStack(spacing: AppConstants.Spacing.small) {
//                
//                // TextEditor for feedback input with customized styling.
//                TextEditor(text: $feedbackText)
//                    .frame(height: 150)
//                    .padding()
//                    .background(Color(UIColor.systemGray6))
//                    .cornerRadius(10)
//                    .overlay(
//                        RoundedRectangle(cornerRadius: AppConstants.Sizes.cornerRadius)
//                            .stroke(Color(UIColor.systemGray4), lineWidth: 1)
//                    )
//                    .padding(.bottom, 20)
//                Button {
//                    triggerVibration(for: .impactOccurred)
//                    sendFeedback()
//                } label: {
//                        MidStringView(title: "Send")
//                    
//                }
//                .customButtonStyle(color: nil, backGroundColor: settingModl.selectedAccentColor)
//            }
//            Spacer()
        }
        .navigationBarTitle("Feedback", displayMode: .large)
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
    
    // MARK: - Send Feedback Action
    /// Action to handle the sending of feedback.
    private func sendFeedback() {
        // Placeholder action for sending feedback.
        // Implement your logic for handling the feedback submission here.
        print("Feedback sent: \(feedbackText)")
        
        // Optionally, you could clear the text after sending.
        feedbackText = ""
        
        // Optionally, dismiss the view after sending.
        self.presentationMode.wrappedValue.dismiss()
    }
}

struct FeedbackView_Previews: PreviewProvider {
    static var previews: some View {
        FeedbackView(settingModl: SettingViewModel())
    }
}
