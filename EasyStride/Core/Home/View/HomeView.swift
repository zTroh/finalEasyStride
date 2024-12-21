import SwiftUI
import Vortex
import NavigationTransitions
import SwiftData
import Shimmer


// MARK: - HomeView
struct HomeView: View {
    // MARK: - State Objects
    @State private var homeVModel = HomeViewModel() // ViewModel for managing home view state
//    @State var addActivityVModel = AddActivityModelView()
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @State var currentDay: EasyStride?
    @Environment(\.modelContext) private var modelContext // Access to SwiftData context
    @State private var showHistory = false
    @State private var showSettingsView = false
    @State private var addActivity = false
    @State private var showFireWorks = false
    @State private var messageOffset: CGFloat = -800
    @State private var statusScale: CGFloat = 0.0
    @State private var showingInspector: Bool = false
    @State private var showBottomSheet = false
//    @State private var selectedReminder: ReminderDataModel?
//    @State private var selectedRoutine: RepeatedActivityDataModel?
    // MARK: - Body
    var body: some View {
        ZStack {
            BackgroundColor() // Background gradient or color animation
            VStack {
                mainContent
                MainContent(homeVModel: homeVModel, passUpCurrentDay: $currentDay, statusScale: $statusScale, showingInspector: $showingInspector)
            }
            .safeAreaPadding(.top)
            .sheet(isPresented: $showSettingsView) {
                CreateReminderView(dismiss: $addActivity)
            }
            .sheet(isPresented: $addActivity) {
                AddActivityView(currentDay: currentDay, dismiss: $addActivity)
            }
            .onAppear {
                withAnimation(.easeIn(duration: 0.7)) {
                    messageOffset = 0
                    showBottomSheet = true
                }
            }
            .toolbar( .hidden)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                        if currentDay?.status != Status.none {
                            editButton
                        }
                    
                }
            }
        }

    
        .sheet(isPresented: $showingInspector, onDismiss: {
//            homeVModel.selectedReminder = nil
//            homeVModel.selectedRoutine = nil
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
                Button {
                    
                } label: {
                    HStack {
                        
                        SubHeaderIconView(iconName: AppConstants.IconNames.trashCan)
                        Text("Delete")
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: 80)
                .background(.red)
                
                .cornerRadius(AppConstants.Sizes.cornerRadius)
                
                Button {
                    
                } label: {
                    HStack {
                        SubHeaderIconView(iconName: AppConstants.IconNames.edit)
                        Text("Edite")
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: 80)
                .background(.blue)
                .cornerRadius(AppConstants.Sizes.cornerRadius)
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

// MARK: - Subviews & Helpers
extension HomeView {
    private var mainContent: some View {
        if currentDay?.status == .checked {
            HeaderMessage(
                message:  homeVModel.accomplishedGoalMessages,
                messageOffset: messageOffset
            )
            .transition(.slide)
        } else if currentDay?.status == .xmark {
            HeaderMessage(
                message: homeVModel.incompleteGoalMessages
                ,
                messageOffset: messageOffset
            )
            .transition(.slide)
            
        } else if  currentDay?.status == .neutral {
            HeaderMessage(
                message: homeVModel.partiallyAccomplishedMessages ,
                messageOffset: messageOffset
            )
            .transition(.slide)
        } else {
            HeaderMessage(
                message: homeVModel.headerMessage,
                messageOffset: messageOffset
            )
            .transition(.slide)
        }
    }
    
    private var editButton: some View {
        Button{
            withAnimation {
                deleteEasyStride()
            }
        }label: {
            HeaderIconView(iconName: AppConstants.IconNames.edit, color: .white)
        }
    }
    
    // Delete EasyStride
    private func deleteEasyStride() {
        withAnimation {
            currentDay?.status = Status.none
        }
        saveContext()
    }
    
    // Save the context after any changes
    private func saveContext() {
        do {
            try modelContext.save() // Attempt to save the context
            print("Context saved successfully!")
        } catch {
            print("Failed to save context: \(error.localizedDescription)") // Detailed error message
        }
    }
}
fileprivate struct MainContent: View {
    @Query private var currentDay: [EasyStride]
    @Environment(SettingViewModel.self) private var settingVModel
    @Environment(\.modelContext) private var modelContext
    var homeVModel: HomeViewModel
    @Binding var passUpCurrentDay: EasyStride?
    
    @State private var animationStates: [(scale: CGFloat, offset: CGFloat, visible: Bool)] = Array(repeating: (3.0, -300, false), count: 3)
    @Binding var statusScale: CGFloat
    @Binding  var showingInspector: Bool
    @State private var sidePosition: CGFloat = 0
    @State private var dragOffset: CGSize = .zero
    init( homeVModel: HomeViewModel, passUpCurrentDay:Binding<EasyStride?>, statusScale:Binding<CGFloat>,showingInspector: Binding<Bool>) {
        self.homeVModel = homeVModel
        self._passUpCurrentDay = passUpCurrentDay
        _currentDay = Query(filter: EasyStride.currentPredicate())
        self._statusScale = statusScale
        self._showingInspector = showingInspector
        print("loading from the MainContent ")

    }
    
    var body: some View {
        ZStack {
            VStack {
                //            DisplayBothRepeatAndReminderActivityView()
                // Safely unwrap the first day and handle `status` being nil or `.none`
                if sidePosition == 0  {
                    DisplayBothRepeatAndReminderActivityView(currentDay: passUpCurrentDay, sidePosition: $sidePosition, dragOffset: $dragOffset, showingInspector: $showingInspector)
                }
                if let firstDay = currentDay.first, let status = currentDay.first?.status,currentDay.first?.status != Status.none {
                    Spacer()
                    AnswerStatus(
                        image: homeVModel.convert(dayStatus: status),
                        color: settingVModel.returnStatusColor(dayStatus: status), sidePosition: sidePosition,
                        scale: $statusScale
                    )
                    .onTapGesture(perform: {
                        sidePosition = UIScreen.main.bounds.width
                        deleteEasyStride()
                    })
                    .onAppear {
                        passUpCurrentDay = firstDay
                    }
                    Spacer()
                } else {
                    Spacer()
                    iconRowView
                }
            }
            .animation(.easeInOut, value: currentDay) // Smooth animation for UI changes
            //            DisplayBothRepeatAndReminderActivityView(currentDay: passUpCurrentDay)
            
            // Left Grabber (appears when view is off the left side)
            if (sidePosition > 0 || sidePosition < 0 ){
                GrabberView()
                    .position(x: 20, y: UIScreen.main.bounds.height / 2) // Position the
                    .onTapGesture {
                        withAnimation(.spring()) {
                            sidePosition = 0 // Bring the view back to center when dragged
                            dragOffset = .zero
                        }
                    }
            }
            if (sidePosition > 0 || sidePosition < 0 ) {
                GrabberView()
                    .position(x: UIScreen.main.bounds.width - 20, y: UIScreen.main.bounds.height / 2) // Position the grabber on the right
                    .onTapGesture {
                        withAnimation(.spring()) {
                            sidePosition = 0 // Bring the view back to center when dragged
                            dragOffset = .zero
                        }
                    }
            }
        }
    }
    
    private var iconRowView: some View {
        HStack {
            ForEach(0..<animationStates.count, id: \.self) { index in
                imageView(index: index)
                if index < animationStates.count - 1 {
                    Spacer()
                }
            }
        }
        .padding(.horizontal)
        .onAppear {
            withAnimation {
                startAnimationSequence()
            }
        }
    }
    // Delete EasyStride
    private func deleteEasyStride() {
        withAnimation {
            currentDay.first?.status = Status.none
        }
        saveContext()
    }
    private func imageView(index: Int) -> some View {
        let status: Status = index == 0 ? .checked : (index == 1 ? .xmark : .neutral)
        let (scale, offset, isVisible) = animationStates[index]
        
        return Group {
            if isVisible {
                Button {
                    withAnimation {
                        saveEasyStride(dayStatus: status)
                        sidePosition = UIScreen.main.bounds.width
                    }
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
    private func saveEasyStride(dayStatus: Status){
        guard let currentDay = currentDay.first else {
            let currentDate = Date()
            let item = EasyStride(date: currentDate, dayOfMonth: Calendar.current.component(.day, from: currentDate), status: dayStatus, dateMarked: currentDate)
            
            modelContext.insert(item)
            saveContext()
            passUpCurrentDay = item
            return
        }
        currentDay.status = dayStatus
        passUpCurrentDay = currentDay
        saveContext()
    }
    // Save the context after any changes
    private func saveContext() {
        do {
            try modelContext.save() // Attempt to save the context
            print("Context saved successfully!")
        } catch {
            print("Failed to save context: \(error.localizedDescription)") // Detailed error message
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
    let messageOffset: CGFloat
    var body: some View {
        HeaderMessageView(message: message, color: Color.white)
//            .offset(y: messageOffset)
            .padding(.horizontal)
            .onAppear{
                // Example usage:
                let today = Date()
                let dayOfWeek = getDayOfWeek(from: today)
                print("Today is: \(dayOfWeek)") // Output could be: "Today is: Monday"
                
            }
    }
}

fileprivate struct AnswerStatus: View {
    let image: String            // Name of the image to display
    let color: Color             // The color to apply to the image
    let sidePosition: CGFloat
    @Binding var scale: CGFloat  // The scale of the image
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
                    }
                }
        }
    }
}
fileprivate struct AddActivityButton: View {
    @Binding var addActivity: Bool
    var body: some View {
        Button {
            withAnimation {
                addActivity.toggle()
            }
        } label: {
            HStack {
                StringButtonIconView(title: "plus")
                StringButtonView(title: AppConstants.ButtonTitle.addActivity)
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

// Get the current day of the week from a date
func getDayOfWeek(from date: Date) -> String {
    let calendar = Calendar.current
    _ = calendar.component(.weekday, from: date) // 1 = Sunday, 2 = Monday, etc.
    
    let dateFormatter = DateFormatter()
    dateFormatter.dateFormat = "EEEE" // "EEEE" gives you the full day name (e.g., "Monday")
    
    // Get the day name from the date
    return dateFormatter.string(from: date)
}
