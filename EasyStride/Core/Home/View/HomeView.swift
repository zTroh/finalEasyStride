import SwiftUI
import Vortex
import SwiftData
import Shimmer


// MARK: - HomeView

/// The main view of the application.
///
/// - Displays a background with a header and main content.
/// - Manages navigation to other views such as the `InspectorView`.
struct HomeView: View {
    // MARK: - State Objects
    
    /// The ViewModel responsible for managing the state of the `HomeView`.
    @State private var homeVModel = HomeViewModel()
    
    /// Environment object for accessing application settings.
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    
    /// Tracks the currently selected day.
    @State private var currentDay: EasyStride?
    
    /// Indicates whether the settings view is currently being shown.
    @State private var showSettingsView = false
    
    /// Indicates whether the inspector sheet is currently being shown.
    @State private var showingInspector: Bool = false
    
    // MARK: - Body
    
    /// The main body of the `HomeView`.
    ///
    /// - Combines a background, main content, and navigation to the inspector sheet.
    /// - Monitors application lifecycle events such as entering the background or becoming active.
    var body: some View {
        ZStack {
            // Background gradient or animation
            BackgroundColor()
            
            // Main content stack
            VStack {
                mainContent
                MainContent(
                    homeVModel: homeVModel,
                    passUpCurrentDay: $currentDay,
                    showingInspector: $showingInspector
                )
            }
        }
        // Sheet for InspectorView
        .sheet(isPresented: $showingInspector, onDismiss: homeVModel.resetSelection) {
            InspectorView(homeVModel: homeVModel, currentDay: currentDay)
                .presentationDetents([.medium, .large]) // Customizable detents for sheet size
                .presentationBackgroundInteraction(.automatic) // Allows interactions with background content
                .presentationCompactAdaptation(.sheet) // Adapts to sheet presentation
                .presentationDragIndicator(.visible) // Displays drag indicator at the top
        }
        // Application lifecycle event handlers
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in
            // Handle actions when the app enters the background
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            // Handle actions when the app becomes active
        }
        // Cleanup when the view disappears
        .onDisappear {
            // Perform necessary cleanup
        }
        // Enforce dark mode for the view
        .preferredColorScheme(.dark)
    }
}

// MARK: - Subviews & Helpers
extension HomeView {
    private var mainContent: some View {
        let message = homeVModel.getHeaderMessage(for: currentDay?.status)
        return HeaderMessageView(message: message, color: .white)
            .padding(.horizontal)
    }
}
// MARK: - Inspector View
fileprivate struct InspectorView: View {
    var homeVModel: HomeViewModel
    let currentDay: EasyStride?
    @Environment(\.modelContext) private var modelContext
    @Environment(\.presentationMode) var presentationMode
    @State private var editeActivity = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: AppConstants.Spacing.medium) {
                // Details for Reminder or Routine
                if let reminder = homeVModel.selectedReminder {
                    detailSection(
                        content: ReminderDetailView(reminder: reminder),
                        status: reminder.status,
                        onStatusChange: { toggleReminderCompletion(reminder) }
                    )
                }
                
                if let routine = homeVModel.selectedRoutine {
                    detailSection(
                        content: RoutineDetailView(routine: routine),
                        status: routine.status,
                        onStatusChange: { toggleRoutineCompletion(routine) }
                    )
                }
                
                Divider()
                
                // Action Buttons
                actionButtons
            }
            .padding(.horizontal)
            .navigationBarTitleDisplayMode(.inline)
            .navigationTitle(homeVModel.selectedReminder != nil ? "Reminder Details" : "Routine Details")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    closeButton
                }
            }
            .sheet(isPresented: $editeActivity) {
                RepeatedActivityView()
            }
        }
    }
}
/// Detail view for Reminder
fileprivate struct ReminderDetailView: View {
    let reminder: ReminderDataModel
    var body: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
            MainTextView(title: reminder.activities.name,color: .white)
            VStack(alignment: .leading) {
                SubTextView(title: getMonthAndYear(from: reminder.date),color: .white)
                if let time = reminder.time {
                    SubTextView(title: getTime(from: time),color: .white)
                }
            }
        }
    }
}

/// Detail view for Routine
fileprivate struct RoutineDetailView: View {
    let routine: RoutineDataModel
    var body: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
            MainTextView(title: routine.title.name,color: .white)
            HStack {
                ForEach(routine.selectedDays, id: \.rawValue) { day in
                    SubTextView(title: day.rawValue.capitalized, color: .white)
                }
            }
        }
    }
    
}
/// Toggle button for completion status
fileprivate struct StatusToggle: View {
    let status: ReminderStatus
    let onToggle: () -> Void
    var body: some View {
        CheckBoxIconView(iconName: status == .complete ? "checkmark.circle.fill" : "circle.fill")
            .colorMultiply(status == .complete ? Color.green : Color.white)
            .overlay{
                Circle()
                    .stroke(Color.white, lineWidth: 2)
            }
            .onTapGesture(perform: onToggle)
    }
    
}
// MARK: - Subviews
extension InspectorView {
    /// Section for displaying details of a reminder or routine
    private func detailSection(
        content: some View,
        status: ReminderStatus,
        onStatusChange: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.medium) {
            HStack {
                content
                Spacer()
                StatusToggle(status: status, onToggle: onStatusChange)
            }
        }
    }
    
    /// Action Buttons for Edit and Delete
    private var actionButtons: some View {
        HStack(spacing: AppConstants.Spacing.medium) {
            ActionButton(iconName: AppConstants.IconNames.edit, text: .edit) {
                editeActivity.toggle()
            }
            ActionButton(iconName: AppConstants.IconNames.trashCan, text: .delete) {
                deleteActivity()
            }
        }
    }
    
    /// Close Button in Toolbar
    private var closeButton: some View {
        Button {
            presentationMode.wrappedValue.dismiss()
        } label: {
            SubHeaderIconView(iconName: AppConstants.IconNames.exitXmark)
        }
    }
}

// MARK: - Helpers
extension InspectorView {
    /// Toggle completion for a reminder
    private func toggleReminderCompletion(_ reminder: ReminderDataModel) {
        withAnimation {
            reminder.status = reminder.status == .complete ? .pending : .complete
            saveContext()
        }
    }
    
    /// Toggle completion for a routine
    private func toggleRoutineCompletion(_ routine: RoutineDataModel) {
        withAnimation {
            routine.status = routine.status == .complete ? .pending : .complete
            updateCurrentDay(for: routine)
            saveContext()
        }
    }
    
    /// Update the current day activities for a routine
    private func updateCurrentDay(for routine: RoutineDataModel) {
        guard let currentDay = currentDay else { return }
        
        if routine.status == .pending {
            currentDay.activities.removeAll(where: { $0.id == routine.id })
        } else {
            let activity = ActivityEmoji(id: routine.id, name: routine.title.name)
            currentDay.activities.append(activity)
        }
    }
    
    /// Delete the selected activity
    private func deleteActivity() {
        if let reminder = homeVModel.selectedReminder {
            modelContext.delete(reminder)
        } else if let routine = homeVModel.selectedRoutine {
            modelContext.delete(routine)
        }
        presentationMode.wrappedValue.dismiss()
    }
    
    /// Save changes to the context
    private func saveContext() {
        do {
            try modelContext.save()
            print("Context saved successfully!")
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
        }
    }
}

enum IntrospectionActionButton: String {
    case edit
    case delete
}
fileprivate struct ActionButton: View {
    let iconName: String
    let text: IntrospectionActionButton
    let action: () -> Void
    
    var body: some View {
        Button {
            action()
        } label: {
            HStack {
                SettingSectionIconView(iconName: iconName)
                MidStringView(
                    title: text.rawValue.capitalized)
            }
        }
        .padding()
        .customButtonStyle(color: .white, backGroundColor: text == .edit ? Color.green : Color.red)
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
                        homeVModel: homeVModel, currentDay: passUpCurrentDay,
                        sidePosition: $sidePosition,
                        dragOffset: $dragOffset,
                        showingInspector: $showingInspector
                    )
                } else {
                    Spacer()
                }
                
                if let firstDay = currentDay.first, let status = firstDay.status, status != .none {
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
    
    var body: some View {
        if UIDevice.current.userInterfaceIdiom == .phone {
            ScalableImageView(imageName: image, baseSize: sidePosition == 0 ? 150 : 200, sizeMultiplier: 2.0, maxSize:sidePosition == 0 ? 200 : 250)
                .foregroundColor(color)
                .shadowModifier(radius: 10, xy: 5)
            
        } else {
            ScalableImageView(imageName: image, baseSize: sidePosition == 0 ? 200 : 250, sizeMultiplier: 2.0, maxSize:sidePosition == 0 ? 250 : 300)
                .foregroundColor(color)
                .shadowModifier(radius: 10, xy: 5)
        }
    }
}

#Preview {
    HomeView()
        .environment(SettingViewModel())
        .environment(HistoryViewModel())
        .environment(AddActivityModelView())
}

