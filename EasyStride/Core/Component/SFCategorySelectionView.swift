import SwiftUI
import SwiftData
import SFSymbolPicker

// MARK: - Symbol + Category Creation Screen
struct SFCategorySelectionView: View {
    
    @Bindable var addVModal: AddActivityModelView
    @State private var searchText: String = ""
    @State private var showRequiredText = false
    @State private var pickSymbol = false
    @State private var alert: AppAlert?
    @Environment(\.presentationMode) var presentationMode
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    @Environment(\.colorScheme) private var colorScheme
    
    var modelContext: ModelContext
    var showExitButton: Bool = false
    // Computed property to filter SF Symbols based on search
    var filteredSymbols: [String] {
        if searchText.isEmpty {
            return AppConstants.IconNames.sfSymbols
        } else {
            return AppConstants.IconNames.sfSymbols.filter { $0.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        ScrollView(){
            VStack(spacing: AppConstants.Spacing.medium) {
                
                // MARK: - Search Bar
                //                GroupBox {
                //                    SearchFiledView(searchText: $searchText)
                //                }
                
                // MARK: - Category Fields (name, note, image preview)
                ZStack {
                    CreateCatgoryView(
                        addVModal: addVModal,
                        image: addVModal.categoryImage,
                        showRequiredText: showRequiredText,
                        name: $addVModal.categoryName,
                        note: $addVModal.categoryNote, pickSymbol: $pickSymbol,
                        color: addVModal.categoryColor
                    )
                }
                .padding()
                .background(Color(settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black).opacity(0.6))
                .cornerRadius(AppConstants.Sizes.cornerRadius)
                
                // MARK: - Color Picker
                ZStack {
                    HStack {
                        ColorPicker(selection: $addVModal.categoryColor) {
                            DefaultTextView(title: "Background", color: settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .black : .white : settingVModel.backgroundColor() == .dark ? .black : .white)
                        }
                        SelectColorView(color: $addVModal.categoryColor, enableVibrationFeedback: settingVModel.inAppHaptics)
                    }
                }
                .padding()
                .background(Color(settingVModel.selectedBackgroundColor == .system ? colorScheme == .dark ? .white : .black : settingVModel.backgroundColor() == .dark ? .white : .black).opacity(0.6))
                .cornerRadius(AppConstants.Sizes.cornerRadius)
                
            }
            .padding()
            .navigationTitle("Create Categories")
            .navigationBarTitleDisplayMode(.inline)
            .customNavigationBarColor(titleColor: UIColor(settingVModel.selectedAccentColor))
            .sheet(
                isPresented: $pickSymbol,
                content: {
                    SymbolView(
                        loader: .init(),
                        selectedSymbol: $addVModal.categoryImage
                    )
                    
                    
                })
            .onAppear {
                // If editing an existing category, preload its data
                if let editCat = addVModal.editCategorie {
                    addVModal.categoryColor = Color(hex: editCat.colorHex) ?? .gray
                    addVModal.categoryNote = editCat.notes ?? ""
                    addVModal.categoryName = editCat.name
                    addVModal.categoryImage = editCat.icon
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    AddButton(color: settingVModel.selectedAccentColor, enableVibration: settingVModel.inAppHaptics) {
                        handleCreateCategory()
                        
                    }
                }
                if showExitButton {
                    ToolbarItem(placement: .topBarLeading) {
                        SubNavigationCloseButtonView(presentationMode: presentationMode, enableVibration: settingVModel.inAppHaptics, color: settingVModel.selectedAccentColor)
                        
                    }
                }
            }
        }
        
        
    }
    
    // MARK: - Handle Category Creation or Edit
    private func handleCreateCategory() {
        // Validate required name
        guard !addVModal.categoryName.isEmpty else {
            showRequiredText = true
            return
        }
        
        // Editing existing category
        if let editCat = addVModal.editCategorie {
            // Update the existing instance instead of creating a new one
            editCat.icon = addVModal.categoryImage
            editCat.name = cleanUpSpacing(from: addVModal.categoryName, maxLength: addVModal.categoryMaxCharacterLimit)
            editCat.colorHex = addVModal.categoryColor.toHex() ?? "#FFFFFF"
            editCat.notes = cleanUpSpacing(from: addVModal.categoryNote, maxLength: addVModal.maxCharacterLimit)
            
            // Update the selected categories list if it contains this item
            if let index = addVModal.allSeletedCategories.firstIndex(where: { $0.id == editCat.id }) {
                addVModal.allSeletedCategories[index] = editCat
            }
            
        } else {
            // Create a new category instance
            let newCategory = CategoryModel(
                id: UUID(),
                icon: addVModal.categoryImage,
                name: cleanUpSpacing(from: addVModal.categoryName, maxLength: addVModal.categoryMaxCharacterLimit),
                colorHex: addVModal.categoryColor.toHex() ?? "#FFFFFF",
                notes: cleanUpSpacing(from: addVModal.categoryNote, maxLength: addVModal.maxCharacterLimit)
            )
            
            // Insert into SwiftData
            modelContext.insert(newCategory)
            attemptSaveContext(context: modelContext) {  generatedAlert in
                alert = generatedAlert
            }
            
            // Add to UI selection
            addVModal.allSeletedCategories.append(newCategory)
        }
        
        // Reset state
        showRequiredText = false
        addVModal.editCategorie = nil
        addVModal.categoryName = ""
        addVModal.categoryNote = ""
        addVModal.categoryImage = "house"
        addVModal.categoryColor = .blue
        addVModal.editCategorie = nil
        
        // Close the view
        presentationMode.wrappedValue.dismiss()
    }
}


fileprivate struct SearchFiledView: View {
    @Binding var searchText: String
    
    var body: some View {
        HStack {
            TextField("Search icon", text: $searchText)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.leading)
            
            if !searchText.isEmpty {
                MainIconView(iconName: "eraser.line.dashed")
                    .onTapGesture {
                        searchText = ""
                    }
            }
        }
        .padding(.vertical, 8)
    }
}


fileprivate struct CreateCatgoryView: View {
    @Bindable var addVModal: AddActivityModelView
    
    let image: String
    var showRequiredText: Bool
    
    @Binding var name: String
    @Binding var note: String
    @Binding var pickSymbol: Bool
    var color: Color
    
    var body: some View {
        HStack(spacing: AppConstants.Spacing.small) {
            // Icon preview
            if #available(iOS 20.6, *) {
                Button {
                    pickSymbol.toggle()
                } label: {
                    LargeImageView(iconName: image, color: getTextColor(for: color))
                }
                .padding()
                .glassEffect(
                    .regular
                        .tint(color).interactive(),
                    in: RoundedRectangle(
                        cornerRadius: AppConstants.Sizes.cornerRadius
                    )
                )
                
            } else {
                Button {
                    pickSymbol.toggle()
                } label: {
                    LargeImageView(iconName: image, color: getTextColor(for: color))
                }
                .padding()
                .background(color)
                .cornerRadius(AppConstants.Sizes.cornerRadius)
                
            }
            
            VStack(alignment: .leading, spacing: 6) {
                // Category name field
                TextField("Category name", text: $name)
                    .onChange(of: name) { _, _ in
                        addVModal.enforceTextFieldLimits(prefix: addVModal.categoryMaxCharacterLimit, textField: .categoryNameLimit)
                    }
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .background(RoundedRectangle(cornerRadius: 10)
                        .stroke(showRequiredText ? Color.red : Color.clear, lineWidth: 2)
                    )
                
                if showRequiredText {
                    DefaultTextView(title: "Field is required", color: .red)
                }
                
                // Optional notes field
                TextField("Note (optional)", text: $note)
                    .onChange(of: note) { _, _ in
                        addVModal.enforceTextFieldLimits(prefix: addVModal.maxCharacterLimit, textField: .categoryNoteLimit)
                    }
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            
            // Reset name field
            if !name.isEmpty {
                MainIconView(iconName: "eraser.line.dashed", color: .red)
                    .onTapGesture {
                        name = ""
                    }
            }
        }
    }
}


fileprivate struct AddButton: View {
    var color: Color
    var enableVibration: Bool = true
    let action: () -> Void
    
    var body: some View {
        Button {
            if enableVibration {
                triggerVibration(for: .impactOccurred)
            }
            
            action()
        } label: {
            SubHeaderTextView(title: "Add", color: getTextColor(for: color))
        }
		.applyButtonStyle(tint: color)
    }
}


//struct SFCategorySelectionView_Previews: PreviewProvider {
//    static var previews: some View {
//        SFCategorySelectionView(addVModal: AddActivityModelView(), modelContext: <#ModelContext#>)
//    }
//}


