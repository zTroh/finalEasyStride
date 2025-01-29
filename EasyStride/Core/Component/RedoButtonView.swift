import SwiftUI

struct RedoButtonView: View {
    @Binding var viewState: TodayTasksViewState  // Updated: Using enum-based state
    @Binding var timer: Timer? // Timer for auto-dismissal
    var redoAction: () -> Void // Action to perform on redo button tap

    var body: some View {
        ZStack {
            if viewState == .showRedoButton {
                Button {
                    redoAction()
                } label: {
                    HStack(spacing: AppConstants.Spacing.medium) {
                        HeaderIconView(iconName: "arrow.uturn.backward.circle.fill", color: .white)
                            .padding(AppConstants.Padding.small)
                            .background(.black)
                            .clipShape(Circle())
                        MidStringView(title: "Redo")
                    }
                    .padding(.trailing)
                }
                .padding(AppConstants.Padding.small)
                .background(.green)
                .clipShape(Capsule())
                .transition(.move(edge: .trailing).combined(with: .opacity))
                .animation(.easeInOut, value: viewState)
            }
        }
        .padding()
        .onDisappear {
            timer?.invalidate() // Clean up the timer when the view disappears
        }
    }
}

#Preview {
    RedoButtonView(viewState: .constant(.showRedoButton), timer: .constant(nil)) { }
}
