import SwiftUI


struct CustomBottomSheet<Content: View>: View {
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    @Binding var isPresented: Bool
    @Binding var selectedDay: EasyStride?
    let title: String?
    let screenHeight = UIScreen.main.bounds.height
    let content: Content

    // MARK: - State & Gesture
    @State private var currentHeight: CGFloat
    @GestureState private var dragOffset: CGFloat = 0

    // MARK: - Height ratios
    let midHeightRatio: CGFloat = 0.4   // ◼️ Middle (starting) position

    // Use a computed property so we can use #available correctly
    var maxHeightRatio: CGFloat {
        if #available(iOS 26.0, *) {
            return 0.86  // 🔼 Top position
        } else {
            return 0.9
        }
    }
    // We will add a snap point at the true middle of the screen (0.5) without changing your existing ratios.

    // MARK: - Init
    init(isPresented: Binding<Bool>,selectedDay: Binding<EasyStride?>, title: String?, @ViewBuilder content: @escaping () -> Content) {
        self._isPresented = isPresented
        self._selectedDay = selectedDay
        self.title = title
        self.content = content()
        _currentHeight = State(initialValue: UIScreen.main.bounds.height * 0.5) // Start at true middle
    }

    var body: some View {
        ZStack(alignment: .top) {
            if #available(iOS 26.0, *) {
                if isPresented {
                    VStack(spacing: 0) {
                        // MARK: - Drag Handle
                        Capsule()
                            .fill(Color.gray.opacity(0.6))
                            .frame(width: 50, height: 5)
                            .padding(AppConstants.Spacing.small)

                        // MARK: - Title
                        ZStack {
                            SubHeaderTitleView(title: title ?? "", color: settingVModel.selectedAccentColor)
                            if selectedDay != nil {

                                Button {
                                    withAnimation {
                                        selectedDay = nil
                                    }
                                } label: {
                                    SubHeaderTitleView(title: "All", color: settingVModel.selectedAccentColor)
                                }.padding(.trailing)
                                    .frame(
                                        maxWidth: .infinity,
                                        alignment: .trailing
                                    )
                                    .buttonStyle(.bordered)
                            }
                        }
                        .padding(.bottom, AppConstants.Spacing.small)

                        Divider()

                        // MARK: - Content
                        content
                            .frame(maxHeight: .infinity)
                            .padding(.horizontal)

                    }
                    .frame(width: screenWidth, height: currentHeight)
                    .background(
                        RoundedRectangle(cornerRadius: 22)
                            .glassEffect(
                                .regular.interactive(),
                                in: RoundedRectangle(cornerRadius: 22)
                            )
                    )
                    .offset(y: (screenHeight - currentHeight) / 1.5) // position from bottom
                    
                    .gesture(
                        DragGesture()
                            .updating($dragOffset) { value, state, _ in
                                state = value.translation.height
                            }
                            .onChanged { value in
                                DispatchQueue.main.async {
                                    let newHeight = currentHeight - value.translation.height
                                    let minHeight = screenHeight * midHeightRatio   // keep your existing lower bound
                                    let maxHeight = screenHeight * maxHeightRatio

                                    // Clamp within existing bounds
                                    if newHeight >= minHeight && newHeight <= maxHeight {
                                        currentHeight = newHeight
                                    }
                                }
                            }
                            .onEnded { value in
                                let proposed = currentHeight - value.translation.height
                                let minHeight = screenHeight * midHeightRatio
                                let maxHeight = screenHeight * maxHeightRatio
                                let middle = screenHeight * 0.5 // NEW: true middle snap point

                                // Snap to whichever is closest: bottom(min), middle(0.5), or top(max)
                                let stops = [minHeight, middle, maxHeight]
                                let nearest = stops.min(by: { abs($0 - proposed) < abs($1 - proposed) }) ?? middle

                                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                    currentHeight = nearest
                                }
                            }
                    )
                }
            } else {
                if isPresented {
                    VStack(spacing: 0) {
                        // MARK: - Drag Handle
                        Capsule()
                            .fill(Color.gray.opacity(0.6))
                            .frame(width: 50, height: 5)
                            .padding(AppConstants.Spacing.small)

                        ZStack {
                            SubHeaderTitleView(title: title ?? "", color: settingVModel.selectedAccentColor)
                            if selectedDay != nil {

                                Button {
                                    withAnimation {
                                        selectedDay = nil
                                    }
                                } label: {
                                    SubHeaderTitleView(title: "All", color: settingVModel.selectedAccentColor)
                                }.padding(.trailing)
                                    .frame(
                                        maxWidth: .infinity,
                                        alignment: .trailing
                                    )
                                    .buttonStyle(.bordered)
                            }
                        }
                        .padding(.bottom, AppConstants.Spacing.small)

                        Divider()

                        // MARK: - Content
                        content
                            .frame(maxHeight: .infinity)
                            .padding(.horizontal)
                        RoundedRectangle(cornerRadius: 22)
                            .fill(.clear)
                            .frame(height: 100) // space for safe area / interaction buffer

                    }
                    .frame(width: screenWidth, height: currentHeight)
                    .background(
                        RoundedRectangle(cornerRadius: 22)
                            .fill(
                                settingVModel.selectedBackgroundColor == .system
                                    ? (colorScheme == .dark ? Color(AppConstants.Colors.lightDarkColor) : .white)
                                    : (settingVModel.backgroundColor() == .dark ? Color(AppConstants.Colors.lightDarkColor) : .white)
                            )
                            .shadow(radius: 3)
                            
                    )
                    .offset(y: (screenHeight - currentHeight) / 1.5) // position from bottom
                    .gesture(
                        DragGesture()
                            .updating($dragOffset) { value, state, _ in
                                state = value.translation.height
                            }
                            .onChanged { value in
                                DispatchQueue.main.async {
                                    let newHeight = currentHeight - value.translation.height
                                    let minHeight = screenHeight * midHeightRatio
                                    let maxHeight = screenHeight * maxHeightRatio

                                    // Clamp within existing bounds
                                    if newHeight >= minHeight && newHeight <= maxHeight {
                                        currentHeight = newHeight
                                    }
                                }
                            }
                            .onEnded { value in
                                let proposed = currentHeight - value.translation.height
                                let minHeight = screenHeight * midHeightRatio
                                let maxHeight = screenHeight * maxHeightRatio
                                let middle = screenHeight * 0.7 // NEW: middle snap point for older iOS

                                // Snap to whichever is closest: bottom(min), middle(0.5), or top(max)
                                let stops = [minHeight, middle, maxHeight]
                                let nearest = stops.min(by: { abs($0 - proposed) < abs($1 - proposed) }) ?? middle

                                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                    currentHeight = nearest
                                }
                            }
                    )
                }
            }
        }
    }

    // Convenience
    private var screenWidth: CGFloat {
        UIScreen.main.bounds.width
    }
}
