import SwiftUI
import MessageUI
import UIKit

struct FeedbackView: View {
    // State variable to hold the user's feedback input.
    @State private var feedbackText: String = ""

    // ObservedObject to observe changes in the SettingViewModel, particularly for colors.
    var settingModl: SettingViewModel
    var colorScheme: ColorScheme
    // Environment property to access the current color scheme (light/dark mode).
    @Environment(\.colorScheme) private var currentMode

    // Environment property to manage view presentation, used for dismissing the view.
    @Environment(\.presentationMode) private var presentationMode

    @State private var showMailView = false
    @State private var showAlert = false
    @State private var resultMessage = ""
    @State private var showShareSheet = false
    @State private var shareSheetItems: [Any] = []
    @State private var copiedEmail = false

    let maxCharacters = 500
    let developerEmail = "datatechmaestro.com" // 🔧 Change this to your email

    // You must include an image named "AppLogo" in your asset catalog for this to work.
    var appLogo: UIImage? {
        UIImage(named: "AppLogo")
    }
    @State private var alert: AppAlert?
    var body: some View {
        ScrollView(.vertical) {

            VStack(spacing: AppConstants.Spacing.medium) {
                ScalableImageView(
                    imageName: AppConstants.IconNames.handThumbsup,
                    baseSize:  80 ,
                    sizeMultiplier: 2.0,
                    maxSize: 130
                )
                // Informational text for the user.


                VStack(spacing: AppConstants.Spacing.small) {

                    // TextEditor for feedback input with customized styling.
                    TextEditor(text: $feedbackText)
                        .frame(height: 150)
                        .padding()
                        .overlay(
                            RoundedRectangle(cornerRadius: AppConstants.Sizes.cornerRadius)
                                .stroke(Color.gray.opacity(0.4))
                        )
                        .onChange(of: feedbackText) {
                            if feedbackText.count > maxCharacters {
                                feedbackText = String(feedbackText.prefix(maxCharacters))
                            }
                        }
                    HStack {
                        Text("\(feedbackText.count)/\(maxCharacters) characters")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Spacer()
                    }

                    SendEmailButton(color: settingModl.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingModl.backgroundColor() == .dark ? .white : .black) {
                        if feedbackText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {

                            alert = AppAlert(
                                title: "Empty Message",
                                message: "Message can't be empty.",
                                cancelText: "Okay"
                            )

                        } else if MFMailComposeViewController.canSendMail() {

                                // Auto fill dev email via mailto link.
                                let subject = "EayStried User"
                                let encodedSubject = subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                                let encodedBody = feedbackText.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                                let mailtoString = "mailto:\(developerEmail)?subject=\(encodedSubject)&body=\(encodedBody)"
                                if let mailtoURL = URL(string: mailtoString) {
                                    shareSheetItems = [mailtoURL] + (appLogo != nil ? [appLogo!] : [])
                                } else {
                                    resultMessage = "Unable to create mailto link."
                                    showAlert = true
                                }

                        } else {
                            var items: [Any] = [feedbackText]

                            if let logo = appLogo {
                                items.append(logo)
                            }
                            shareSheetItems = items
                        }
                    }
                }


                VStack(spacing: 4) {
                    Text("Developer Email:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Button(action: {
                        UIPasteboard.general.string = developerEmail
                        copiedEmail = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { copiedEmail = false }
                    }) {
                        HStack(spacing: 4) {
                            Text(developerEmail)
                                .font(.body)
                                .foregroundColor(.blue)
                                .underline()
                            Image(systemName: copiedEmail ? "checkmark.circle.fill" : "doc.on.doc")
                                .foregroundColor(copiedEmail ? .green : .blue)
                                .font(.subheadline)
                        }
                    }
                    .buttonStyle(.plain)
                    Text(copiedEmail ? "Copied!" : "Tap to copy email")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .padding(.top)
                Divider()
                MidStringView(
                    title: "We read all feedback you submit carefully, but we are unable to respond to every single one.",
                    color: settingModl.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingModl
                        .backgroundColor() == .dark ? .white : .black
                )

            }
            .reusableAlert($alert)
            .padding()
            .navigationBarTitle("Feedback", displayMode: .inline)
            .reusableAlert($alert)
            .customNavigationBarColor(titleColor: UIColor(settingModl.selectedAccentColor))
            .enableSwipeBack() // ✅ Enable Swipe-to-Go-Back
            .sheet(isPresented: $showMailView) {
                MailView(result: .constant(.success(.cancelled)),
                         messageBody: feedbackText,
                         subject: "EayStried User",
                         recipient: developerEmail)
            }
            .sheet(isPresented: $showShareSheet, onDismiss: {
                shareSheetItems = []
                showShareSheet = false
            }) {
                ShareSheet(items: shareSheetItems)
            }
            .onChange(of: shareSheetItems.count) {_, newCount in
                if newCount > 0 {
                    showShareSheet = true
                }
            }
        }
    }

}

struct FeedbackView_Previews: PreviewProvider {
    static var previews: some View {
        FeedbackView(settingModl: SettingViewModel(), colorScheme: .dark)
            .preferredColorScheme(.dark)
    }
}

fileprivate struct SendEmailButton: View {
    let color: Color
    var enablevibration: Bool = true
    let action: () -> Void
    var body: some View {
        if #available(iOS 26.0, *) {
            Button {
                if enablevibration {
                    triggerVibration(for: .impactOccurred)
                }
                action()
            } label: {
                HStack() {
                    MidStringView(title: "Send Email", color: getTextColor(for: color))
                }
                .padding()
                .frame(maxWidth: .infinity)

            }
            .modifier(GlassEffectIfAvailableModifier(color: color))
        } else {
            Button {
                if enablevibration {
                    triggerVibration(for: .impactOccurred)
                }
                action()
            } label: {
                HStack() {
                    MidStringView(title: "Send Email", color: getTextColor(for: color))
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(color)
                .clipShape(Capsule())
            }
        }

    }
}


struct MailView: UIViewControllerRepresentable {
    @Binding var result: Result<MFMailComposeResult, Error>

    let messageBody: String
    let subject: String
    let recipient: String

    class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        var parent: MailView

        init(_ parent: MailView) {
            self.parent = parent
        }

        func mailComposeController(
            _ controller: MFMailComposeViewController,
            didFinishWith result: MFMailComposeResult,
            error: Error?
        ) {
            if let error = error {
                parent.result = .failure(error)
            } else {
                parent.result = .success(result)
            }
            controller.dismiss(animated: true)
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let vc = MFMailComposeViewController()
        vc.mailComposeDelegate = context.coordinator
        vc.setToRecipients([recipient])
        vc.setSubject(subject)
        vc.setMessageBody(messageBody, isHTML: false)

        return vc
    }

    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: Context) {}
}

struct ShareSheet: UIViewControllerRepresentable {
    var items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
