//
//  AddActivityView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/7/24.
//

 /*
  
import SwiftUI

struct AddActivityView: View {
    @State var addActivityVModel = AddActivityModelView()
    var currentDay: EasyStride?
    @Environment(\.modelContext) private var modelContext // Access to SwiftData context
    @FocusState private var isTextFieldFocused: Bool // Controls the keyboard focus
    @Binding var dismiss: Bool // Binding to handle the dismissal of the view.
    @State private var  editActivity = false
    // Limits for characters (screens) and emojis
    
    var body: some View {
        NavigationStack {
            VStack {
                // TextField for user input
                TextField("Enter emoji or text", text: $addActivityVModel.text)
                    .onChange(of: addActivityVModel.text, { oldValue, newValue in
                        addActivityVModel.enforceTextFieldLimits()
                        editActivity = false
                    })
                    .focused($isTextFieldFocused) // Attach the focus state to the TextField
                    .onAppear {
                        // Automatically show the keyboard if no objects are displayed
                        if addActivityVModel.activities.isEmpty {
                            isTextFieldFocused = false
                        }
                    }
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                    .toolbar {
                        // Done button on top of the keyboard
                        ToolbarItemGroup(placement: .keyboard) {
                            Spacer()
                            Button("Add") {
                                addActivityVModel.handleSubmit()
                                saveDay()
                                isTextFieldFocused = false
                            }
                        }
                        ToolbarItem(placement: .principal) {
                            ScalableTextView(bold: true, text: "Add Activity", baseFontSize: 20, sizeMultiplier: 1.3, maxFontSize: 35)
                        }
                        ToolbarItem(placement: .cancellationAction) {
                            //                ExiteButton(dismiss: $dismiss, keysDismiss: $isFirstResponder)
                            ExiteButton(dismiss: $dismiss)
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            StringButtonView(title: editActivity ? "Add" : "Edit", action: {
                                withAnimation {
                                    if editActivity {
                                        saveDay()
                                    }
                                    editActivity.toggle()
                                }
                            })
                        }
                    }
                    .submitLabel(.done)
                    .onSubmit {
                        addActivityVModel.handleSubmit() // Handles Done key on keyboard
                        saveDay()
                    }
                
                // Display the objects in a LazyVGrid with screens (text) full-width and emojis in grid
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Show text (screens) first, taking full width of the device
                        ActivityEmojiText(vModel: addActivityVModel, edit: editActivity)
                        ListItem(vModel: addActivityVModel, edit: editActivity)
                    }
                }
            }
            .padding(.top)
            .onAppear{
                if let currentDay = currentDay {
                    addActivityVModel.addExistingActivity(for: currentDay)
                }
            }
            .navigationTitle("Add Activity")
            .navigationBarTitleDisplayMode(.inline)
            .customNavigationBarColor(titleColor: .white)
        }
    }
    
}
fileprivate struct ExiteButton: View {
    @Binding var dismiss: Bool
    var body: some View {
        SubHeaderIconView(iconName: AppConstants.IconNames.exitXmark, color: .red) {
            dismiss.toggle() // Dismisses the view when the close button is tapped.
        }
    }
}

// MARK: - Private Methods
extension AddActivityView {
    /// Saves the current day's state to the persistent store.
    private func saveDay() {
        guard let currentDay = currentDay else {return}
        addActivityVModel.createActivitiesFromEmojis()
        let newItem = currentDay
        newItem.activities = addActivityVModel.activities
        modelContext.insert(newItem)
        saveContext()
        addActivityVModel.text = ""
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
fileprivate struct ListItem: View {
    var vModel: AddActivityModelView
    var edit: Bool
    private let gridItem:[GridItem] = Array(repeating: GridItem(.flexible()), count: 3)
    var body: some View {
            LazyVGrid(columns: gridItem, spacing:  AppConstants.Spacing.medium) {
                ForEach(vModel.activities.filter { vModel.isEmoji($0.name) }) { activity in
                    Button{
                        if edit {
                            withAnimation {
                                vModel.deleteActivity(activity)
                            }
                        }
                    } label: {
                        AddActivityCellView(activity: activity, activeDelete: edit, smallImage: false, clear: false)
                        
                    }
                    
                }
            }
        
    }
}

fileprivate struct ActivityEmojiText: View {
    var vModel: AddActivityModelView
    var edit: Bool
    private let gridItem:[GridItem] = Array(repeating: GridItem(.flexible()), count: 1)
    var body: some View {
        LazyVGrid(columns: gridItem, spacing:  AppConstants.Spacing.medium) {
            ForEach(vModel.activities.filter { !vModel.isEmoji($0.name) }, id: \.self) { item in
                HStack {
                    Text(item.name)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if edit {
                        Button{
                            withAnimation {
                                vModel.deleteActivity(item)
                            }
                        }label: {
                            DeleteIconView()
                        }
                    }
                }
                .padding()
                .background(.regularMaterial)
                .cornerRadius(10)
            }
        }
        .padding(.horizontal)
    }
}

#Preview {
    AddActivityView(dismiss: .constant(false))
        .environment(AddActivityModelView())
}

*/


import SwiftUI
//import MCEmojiPicker

struct AddActivityView: View {
    @State var addActivityVModel = AddActivityModelView()
    var currentDay: EasyStride?
    @State private var updateActivity:  ActivityEmoji?
    @Environment(\.modelContext) private var modelContext // Access to SwiftData context
    @FocusState private var isTextFieldFocused: Bool // Controls the keyboard focus
    @Binding var dismiss: Bool // Binding to handle the dismissal of the view.
    @State private var  editActivity = false
//    @State private var itemCreating: StringOrEmoji = .string
    
    @State var isPresented = false
    @State var isEditing = false
    var body: some View {
        NavigationStack {
            VStack {
                HStack {
                    Button(addActivityVModel.selectedEmoji) {
                        isPresented.toggle()
                        saveDay(item: .emoji)
                    }.emojiPicker(
                        isPresented: $isPresented,
                        selectedEmoji: $addActivityVModel.selectedEmoji,
                        arrowDirection: .up,
                        horizontalInset: .zero,
                        isDismissAfterChoosing: true,
                        selectedEmojiCategoryTintColor: .systemBlue,
                        feedBackGeneratorStyle: .light
                    )
                    .frame(width: 50, height: 50)
                    .background(.white)
                    .cornerRadius(20)
                    .font(.title)
                    Text("or")
                    // TextField for user input
                    TextField("text", text: $addActivityVModel.text)
                        .onChange(of: addActivityVModel.text, { oldValue, newValue in
                            addActivityVModel.enforceTextFieldLimits()
                            editActivity = false
                        })
                        .focused($isTextFieldFocused)
                }
                .onAppear {
                    // Automatically show the keyboard if no objects are displayed
                    guard let currentDay = currentDay else {return}
                    if currentDay.activities.isEmpty {
                        isTextFieldFocused = true
                    }
                }
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
                .toolbar {
                    // Done button on top of the keyboard
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button("Add") {
                            if isEditing {
                                updatingActivity()
                            } else {
                                saveDay(item: .string)
                                isTextFieldFocused = false
                            }
                        }
                    }
                    ToolbarItem(placement: .principal) {
                        ScalableTextView(bold: true, text: "Add Activity", baseFontSize: 20, sizeMultiplier: 1.3, maxFontSize: 35)
                    }
                    ToolbarItem(placement: .cancellationAction) {
                        //                ExiteButton(dismiss: $dismiss, keysDismiss: $isFirstResponder)
                        ExiteButton(dismiss: $dismiss)
                    }
                }
                .submitLabel(.done)
                .onSubmit {
                    if isEditing {
                        updatingActivity()
                    } else {
                        saveDay(item: .string)
                    }
                }

                VStack(spacing: 20) {
                    // Show text (screens) first, taking full width of the device
                    ActivityEmojiText(vModel: addActivityVModel,currentDay: currentDay!, updateActivity: $updateActivity, edit: editActivity, isEditing: $isEditing)
                                          ListItem(vModel: addActivityVModel,currentDay: currentDay!, edit: editActivity)
                }
            }
            .padding(.top)
            .navigationTitle("Add Activity")
            .navigationBarTitleDisplayMode(.inline)
            .customNavigationBarColor(titleColor: .white)
        }
    }
    
}
fileprivate struct ExiteButton: View {
    @Binding var dismiss: Bool
    var body: some View {
        Button {
            dismiss.toggle()
        } label: {
            SubHeaderIconView(iconName: AppConstants.IconNames.exitXmark)
        }
    }
}

// MARK: - Private Methods
extension AddActivityView {
    /// Saves the current day's state to the persistent store.
    private func saveDay(item: StringOrEmoji) {
        guard let currentDay = currentDay else {return}
        if item == .emoji {
            currentDay.activitiesEmoji.append(addActivityVModel.handleSubmit(stringOrEmoji: .emoji))
        } else {
            if !addActivityVModel.text.isEmpty {
                currentDay.activities.append(addActivityVModel.handleSubmit(stringOrEmoji: .string))
            }
        }
        
        modelContext.insert(currentDay)
        saveContext()
        addActivityVModel.text = ""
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
    private func updatingActivity(){
        guard let activity = updateActivity else {return}
        if !addActivityVModel.text.isEmpty {
            print("pass")
            if let index = currentDay?.activities.firstIndex(where: {$0.id == activity.id}){
                print("pass in side")
                if addActivityVModel.text != activity.name {
                    currentDay?.activities[index] = addActivityVModel.handleSubmit(stringOrEmoji: .string)
                    saveContext()
                    addActivityVModel.text = ""
                    print("saving")
                }
            }
            isEditing = false
        }
    }
}
fileprivate struct ListItem: View {
    @Environment(\.modelContext) private var modelContext // Access to SwiftData context
    var vModel: AddActivityModelView
    var currentDay: EasyStride
    var edit: Bool
    private let gridItem:[GridItem] = Array(repeating: GridItem(.flexible()), count: 3)
    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVGrid(columns: gridItem, spacing:  AppConstants.Spacing.medium) {
                ForEach(currentDay.activitiesEmoji.filter { vModel.isEmoji($0.name) }) { activity in
                    AddActivityCellView(activity: activity, activeDelete: edit, smallImage: false, clear: false)
                        .onTapGesture(count: 2) {
                            deleteActivity(activity: activity)
                        }
                }
            }
        }
    }
    // MARK: - Function 2: Delete an ActivityEmoji for a given key with status check
    func deleteActivity( activity: ActivityEmoji) {
        currentDay.activitiesEmoji.removeAll(where: {$0.id == activity.id})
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

fileprivate struct ActivityEmojiText: View {
    @Environment(\.modelContext) private var modelContext // Access to SwiftData context
    var vModel: AddActivityModelView
    var currentDay: EasyStride
    @Binding var updateActivity: ActivityEmoji?
    var edit: Bool
    @Binding var isEditing: Bool
    private let gridItem:[GridItem] = Array(repeating: GridItem(.flexible()), count: 3)
    var body: some View {
        List {
            ForEach(currentDay.activities, id: \.self) { item in
                Text(item.name)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(isEditing ? updateActivity?.name == item.name ? Color.yellow.opacity(0.3) : Color.clear : Color.clear)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(isEditing ? updateActivity?.name == item.name ?  Color.blue : Color.clear : Color.clear, lineWidth: 2)
                    )
                    .contentShape(Rectangle()) // Make the entire row clickable
                    .onTapGesture {
                        withAnimation {
                            startEditingActivity(activity: item)
                        }
                    }
            }
            .onDelete(perform: deleteActivity)
            VStack {
                ListItem(vModel: vModel, currentDay: currentDay, edit: edit)
            }
        }
    }
    // Start editing an activity
    func startEditingActivity(activity: ActivityEmoji) {
        updateActivity = activity
        vModel.text = activity.name
        isEditing = true
    }
    // Delete activity and save for redo
    func deleteActivity(at indexSet: IndexSet) {
        guard let index = indexSet.first else { return }
        currentDay.activities.remove(at: index)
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

#Preview {
    AddActivityView(dismiss: .constant(false))
        .environment(AddActivityModelView())
}


