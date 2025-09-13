import SwiftUI

struct RedoButtonView: View {
    @Bindable var settingVModel: SettingViewModel
    let colorScheme: ColorScheme
    @Binding var viewState: TodayTasksViewState  // Updated: Using enum-based state
    @Binding var timer: Timer? // Timer for auto-dismissal
    var redoAction: () -> Void // Action to perform on redo button tap

    var body: some View {
        ZStack {
            if viewState == .showRedoButton {
                if #available(iOS 20.0, *) {
                    Button {
                        redoAction()
                    } label: {
                        HStack(spacing: AppConstants.Spacing.medium) {
                            HeaderIconView(iconName: "arrow.uturn.backward.circle.fill")
                                .clipShape(Circle())
                                .foregroundStyle(settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black)
                            DefaultTextView(title: "Redo", color: settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black)
                        }
                        .padding(.trailing)
                    }
                    .padding()
                    .modifier(GlassEffectIfAvailableModifier(color: .clear))
                } else {
                    Button {
                        redoAction()
                    } label: {
                        HStack(spacing: AppConstants.Spacing.medium) {
                            HeaderIconView(
                                iconName: "arrow.uturn.backward.circle.fill",
                                color: getTextColor(
                                    for: settingVModel.selectedAccentColor
                                ),
                                backGround: false
                            )
                            DefaultTextView(title: "Redo")
                        }
                        .padding(.trailing)
                    }
                    .background(settingVModel.selectedAccentColor)
                    .clipShape(Capsule())
                    .transition(.move(edge: .trailing).combined(with: .opacity))
                    .animation(.easeInOut, value: viewState)
                }
            }
        }
        .padding()
        .onDisappear {
            timer?.invalidate() // Clean up the timer when the view disappears
        }
    }
}

#Preview {
    RedoButtonView(settingVModel: SettingViewModel(), colorScheme: .light, viewState: .constant(.showRedoButton), timer: .constant(nil)) { }
}
