import SwiftUI

struct CustomBottomSheet<Content: View>: View {
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    @Binding var isPresented: Bool
    let title: String?
    let screenHeight = UIScreen.main.bounds.height
    let content: Content

    @State private var currentHeight: CGFloat
    @GestureState private var dragOffset: CGFloat = 0

    let minHeightRatio: CGFloat = 0.4 // ✅ 58% of screen height (mid position)
    let maxHeightRatio: CGFloat = 0.864 // ✅ 86% of screen height (top position)

    init(isPresented: Binding<Bool>,title: String?, @ViewBuilder content: @escaping () -> Content) {
        self._isPresented = isPresented
        self.title = title
        self.content = content()
        _currentHeight = State(initialValue: UIScreen.main.bounds.height * 0.5) // ✅ Start at 50%
    }

    var body: some View {
        ZStack(alignment: .top) {
            if isPresented {
                // ✅ Bottom Sheet
                VStack(spacing: 0){
                    // **Drag Indicator**
                    Capsule()
                        .fill(Color.gray.opacity(0.6))
                        .frame(width: 50, height: 5)
                        .padding(AppConstants.Spacing.small)
                    SubHeaderTitleView(title: title ?? "", color: settingVModel.selectedAccentColor)
                        .padding(.bottom, AppConstants.Spacing.small)
                    Divider()
                    // **Sheet Content**
                    content
                        .frame(maxHeight: .infinity)
                        .padding(.horizontal)
                    RoundedRectangle(cornerRadius: 22)
                        .fill(.clear)
                        .frame(height: 200)
                    
                }
                .frame(width: UIScreen.main.bounds.width, height: currentHeight)
                .background(
                    RoundedRectangle(cornerRadius: 22)
                        .fill(settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? Color(AppConstants.Colors.lightDarkColor) : .white  : settingVModel.backgroundColor() == .dark ? Color(AppConstants.Colors.lightDarkColor) :.white)
                        .shadow(radius: 3)
                )
                .offset(y: (screenHeight - currentHeight) / 1.5) // ✅ Ensures it starts in the middle
                .gesture(
                    DragGesture()
                        .updating($dragOffset) { value, state, _ in
                            state = value.translation.height
                        }
                        .onChanged { value in
                            DispatchQueue.main.async {
                                let newHeight = currentHeight - value.translation.height
                                let minHeight = screenHeight * minHeightRatio // 50%
                                let maxHeight = screenHeight * maxHeightRatio // 80%

                                if newHeight >= minHeight && newHeight <= maxHeight {
                                    currentHeight = newHeight // ✅ Follows user drag within limits
                                }
                            }
                        }
                        .onEnded { value in
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7, blendDuration: 0.2)) {
                                let newHeight = currentHeight - value.translation.height
                                let midThreshold = (screenHeight * (minHeightRatio + maxHeightRatio)) / 2

                                if newHeight > midThreshold {
                                    currentHeight = screenHeight * maxHeightRatio // ✅ Expand to 80%
                                } else {
                                    currentHeight = screenHeight * minHeightRatio // ✅ Collapse back to 50%
                                }
                            }
                        }
                )
            }
        }
    }
}
