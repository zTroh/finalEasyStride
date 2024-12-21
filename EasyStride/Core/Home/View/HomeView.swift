import SwiftUI
import Vortex
import NavigationTransitions
import SwiftData
import Shimmer


// MARK: - HomeView
struct HomeView: View {
    // MARK: - State Objects
    @State private var homeVModel = HomeViewModel() // ViewModel for managing home view state
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @State private var currentDay: EasyStride?
    @Environment(\.modelContext) private var modelContext // Access to SwiftData context
    @State private var showSettingsView = false
    @State private var showingInspector: Bool = false
    
    // MARK: - Body
    var body: some View {
        ZStack {
            BackgroundColor() // Background gradient or color animation
            VStack {
                mainContent
                MainContent(homeVModel: homeVModel, passUpCurrentDay: $currentDay,showingInspector: $showingInspector)
            }
            .safeAreaPadding(.top)
        }
        .sheet(isPresented: $showingInspector, onDismiss: {

        }, content: {
            
            if homeVModel.selectedReminder != nil {
                Text("selectedReminder")
                    HStack {
                        Text("\(homeVModel.selectedReminder!.activities.name)")
                        Text("\(homeVModel.selectedReminder!.activities.name)")
                        Text("\(homeVModel.selectedReminder!.activities.name)")
                        CheckBoxIconView(iconName: homeVModel.selectedReminder!.status == .complete ? "checkmark.square.fill" : "square.fill", color: .red)
                    }
                }
            if homeVModel.selectedRoutine != nil {
                Text("selectedRoutine")
                    HStack {
                        Text("\(homeVModel.selectedRoutine!.title)")
                        ForEach(homeVModel.selectedRoutine!.selectedDays,id: \.rawValue) { day in
                        Text("\(day)")
                    }
                        CheckBoxIconView(iconName: homeVModel.selectedRoutine!.status == .complete ? "checkmark.square.fill" : "square.fill", color: .red)
                }

                }
                
            Divider()
            HStack(spacing: AppConstants.Spacing.medium) {
                
                ActionButton(iconName: AppConstants.IconNames.edit, text: "Edited",backgroundColor: .green) {
                }
                ActionButton(iconName: AppConstants.IconNames.trashCan, text: "Delete", backgroundColor: .red) {
                }
            }
            .padding()
            .presentationDetents([.medium, .large])
        })
        
        .presentationBackgroundInteraction(.automatic)
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification), perform: { _ in
            
        })
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification), perform: { _ in
            
        })
        .onDisappear(perform: {
            
        })
        .preferredColorScheme(.dark)
    }
}

fileprivate struct ActionButton: View {
    let iconName: String
    let text: String
    let backgroundColor: Color
    let action: () -> Void
    
    var body: some View {
        Button {
            action()
        } label: {
            HStack {
                SubHeaderIconView(iconName: iconName)
                Text(text)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: 80)
        .background(backgroundColor)
        .cornerRadius(AppConstants.Sizes.cornerRadius)
    }
}

// MARK: - Subviews & Helpers
extension HomeView {
    private var mainContent: some View {
        let message = homeVModel.getHeaderMessage(for: currentDay?.status)
                return HeaderMessageView(message: message, color: .white)
                    .padding(.horizontal)
                    .transition(.slide)
    }
}
fileprivate struct MainContent: View {
    @Query private var currentDay: [EasyStride]
    @Environment(SettingViewModel.self) private var settingVModel
    @Environment(\.modelContext) private var modelContext
    var homeVModel: HomeViewModel
    @Binding var passUpCurrentDay: EasyStride?
    @Binding var showingInspector: Bool
    
    @State private var animationStates: [(scale: CGFloat, offset: CGFloat, visible: Bool)] = Array(repeating: (3.0, -300, false), count: 3)
    @State private var sidePosition: CGFloat = 0
    @State private var dragOffset: CGSize = .zero
    
    init(homeVModel: HomeViewModel, passUpCurrentDay: Binding<EasyStride?>, showingInspector: Binding<Bool>) {
        self.homeVModel = homeVModel
        self._passUpCurrentDay = passUpCurrentDay
        self._showingInspector = showingInspector
        self._currentDay = Query(filter: EasyStride.currentPredicate())
    }
    
    var body: some View {
        ZStack {
            VStack {
                if sidePosition == 0 {
                    DisplayBothRepeatAndReminderActivityView(
                        currentDay: passUpCurrentDay,
                        sidePosition: $sidePosition,
                        dragOffset: $dragOffset,
                        showingInspector: $showingInspector
                    )
                }
                
                if let firstDay = currentDay.first, let status = firstDay.status, status != .none {
                    Spacer()
                    AnswerStatus(
                        image: homeVModel.convert(dayStatus: status),
                        color: settingVModel.returnStatusColor(dayStatus: status),
                        sidePosition: sidePosition
                    )
                    .onTapGesture {
                        handleStatusTap()
                    }
                    .onAppear {
                        passUpCurrentDay = firstDay
                    }
                    Spacer()
                } else {
                    Spacer()
                    iconRowView
                }
            }
            .animation(.easeInOut, value: currentDay)
            grabberViews
        }
    }
    
    private var iconRowView: some View {
        HStack {
            ForEach(0..<animationStates.count, id: \.self) { index in
                imageView(for: index)
                if index < animationStates.count - 1 {
                    Spacer()
                }
            }
        }
        .padding(.horizontal)
        .onAppear {
            startAnimationSequence()
        }
    }
    
    private var grabberViews: some View {
        Group {
            if sidePosition != 0 {
                GrabberView()
                    .position(x: 20, y: UIScreen.main.bounds.height / 2)
                    .onTapGesture {
                        resetSidePosition()
                    }
                
                GrabberView()
                    .position(x: UIScreen.main.bounds.width - 20, y: UIScreen.main.bounds.height / 2)
                    .onTapGesture {
                        resetSidePosition()
                    }
            }
        }
    }
    
    private func handleStatusTap() {
        withAnimation {
            resetAnimationStates()
            sidePosition = UIScreen.main.bounds.width
            changeStatus()
        }
    }
    
    private func resetAnimationStates() {
        // Reset the animation states to ensure `iconRowView` is properly updated
        animationStates = Array(repeating: (3.0, -300, false), count: 3)
    }
    
    private func imageView(for index: Int) -> some View {
        let status: Status = index == 0 ? .checked : (index == 1 ? .xmark : .neutral)
        let (scale, offset, isVisible) = animationStates[index]
        
        return Group {
            if isVisible {
                Button {
                    saveEasyStride(dayStatus: status)
                } label: {
                    ScalableImageView(
                        imageName: homeVModel.convert(dayStatus: status),
                        baseSize: UIDevice.current.userInterfaceIdiom == .phone ? 80 : 120,
                        sizeMultiplier: 1.5,
                        maxSize: UIDevice.current.userInterfaceIdiom == .phone ? 100 : 200
                    )
                    .scaleEffect(scale)
                    .shadowModifier(radius: 3, xy: 3)
                    .offset(y: offset)
                    .transition(.scale)
                    .foregroundStyle(settingVModel.returnStatusColor(dayStatus: status))
                }
            }
        }
        .foregroundColor(.white)
    }
    
    private func saveEasyStride(dayStatus: Status) {
        guard let currentDay = currentDay.first else {
            createNewEasyStride(with: dayStatus)
            return
        }
        updateExistingEasyStride(currentDay, with: dayStatus)
    }
    
    private func createNewEasyStride(with dayStatus: Status) {
        let currentDate = Date()
        let newItem = EasyStride(
            date: currentDate,
            dayOfMonth: Calendar.current.component(.day, from: currentDate),
            status: dayStatus,
            dateMarked: currentDate
        )
        modelContext.insert(newItem)
        saveContext()
        passUpCurrentDay = newItem
    }
    
    private func updateExistingEasyStride(_ existingDay: EasyStride, with dayStatus: Status) {
        existingDay.status = dayStatus
        passUpCurrentDay = existingDay
        saveContext()
    }
    
    private func changeStatus() {
        withAnimation {
            currentDay.first?.status = Status.none
        }
        saveContext()
    }
    
    private func saveContext() {
        do {
            try modelContext.save()
            print("Context saved successfully!")
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
        }
    }
    
    private func resetSidePosition() {
        withAnimation(.spring()) {
            sidePosition = 0
            dragOffset = .zero
        }
    }
    
    private func startAnimationSequence() {
        let delays: [Double] = [0.2, 0.4, 0.6]
        
        for index in delays.indices {
            DispatchQueue.main.asyncAfter(deadline: .now() + delays[index]) {
                withAnimation {
                    animationStates[index].visible = true
                }
                withAnimation(.easeIn(duration: 0.5)) {
                    animationStates[index].scale = 1.0
                    animationStates[index].offset = 0
                }
            }
        }
    }
}


// View for the grabber
fileprivate struct GrabberView: View {
    let activityText = "Tap"
    var body: some View {
        VStack {
            ForEach(Array(activityText), id: \.self) { text  in
                Text(String(text))
            }
        }
        .frame(width: 35)
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(10)
        .offset(y: -200)
    }
}

fileprivate struct SettingIcon: View {
    @Binding var settings: Bool
    var body: some View {
        Button{
            settings.toggle()
        }label: {
            HeaderIconView(iconName: AppConstants.IconNames.settings)
        }
    }
}

fileprivate struct HeaderMessage: View {
    let message: String
    var body: some View {
        HeaderMessageView(message: message, color: Color.white)
            .padding(.horizontal)
    }
}

fileprivate struct AnswerStatus: View {
    let image: String            // Name of the image to display
    let color: Color             // The color to apply to the image
    let sidePosition: CGFloat
    @State private var scale: CGFloat = 0 // The scale of the image
    @State private var animate = false
    
    var body: some View {
        if UIDevice.current.userInterfaceIdiom == .phone {
            ScalableImageView(imageName: image, baseSize: sidePosition == 0 ? 150 : 200, sizeMultiplier: 2.0, maxSize:sidePosition == 0 ? 200 : 250)
                .foregroundColor(color)
                .scaleEffect(scale)
                .shadowModifier(radius: 10, xy: 5)
                .symbolEffect(.breathe,options: .repeat(.periodic), value: animate)
                .onAppear {
                    withAnimation(.easeIn(duration: 0.7)) {
                        scale = 1
                        animate = true
                    }
                }
        } else {
            ScalableImageView(imageName: image, baseSize: sidePosition == 0 ? 200 : 250, sizeMultiplier: 2.0, maxSize:sidePosition == 0 ? 250 : 300)
                .foregroundColor(color)
                .scaleEffect(scale)
                .shadowModifier(radius: 10, xy: 5)
                .symbolEffect(.breathe,options: .repeat(.periodic), value: animate)
                .onAppear {
                    withAnimation(.easeIn(duration: 0.7)) {
                        scale = 1
                        animate = true
                    }
                }
        }
    }
}

#Preview {
    HomeView()
        .environment(SettingViewModel())
        .environment(HistoryViewModel())
        .environment(AddActivityModelView())
}

