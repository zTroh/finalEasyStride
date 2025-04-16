import SwiftUI
import SwiftData

struct SFCategorySelectionView: View {
    // State to track selected symbols
    @Bindable var addVModal:AddActivityModelView
    @State private var searchText: String = ""
    @Environment(\.presentationMode) var presentationMode
    @State private var showRequiredText = false
    var modelContext: ModelContext
    @Environment(SettingViewModel.self) private var settingVModel: SettingViewModel
    var filteredSymbols: [String] {
        if searchText.isEmpty {
            return AppConstants.IconNames.sfSymbols
        } else {
            return AppConstants.IconNames.sfSymbols.filter { $0.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                //            // Search Bar and Clear Button
                GroupBox {
                    SearchFiledView(searchText: $searchText)
                }
                GroupBox {
                    CreateCatgoryView(addVModal: addVModal, image: addVModal.categoryImage, showRequiredText: showRequiredText, name: $addVModal.categoryName, note: $addVModal.categoryNote, color: addVModal.categoryColor)
                }
                GroupBox {
                    HStack {
                        ColorPicker(selection: $addVModal.categoryColor) {
                            HStack {
                                MidStringView(title: "Background", color: settingVModel.backgroundColor() == .dark ? Color.white : Color.black)
                            }
                        }
                        SelectColorView(color: $addVModal.categoryColor)
                    }
                }
                GroupBox {
                    CategoryIconsView(filteredSymbols: filteredSymbols, image: $addVModal.categoryImage, color: addVModal.categoryColor, backgroundColor: settingVModel.backgroundColor() == .dark ? Color.white : Color.black){ name in
                        addVModal.categoryImage = name
                    }
                }
                .navigationTitle("Create Categories")
            }
            .padding()
            .navigationTitle("Today Tasks")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    AddButton(color: settingVModel.selectedAccentColor){
                        if addVModal.categoryName.isEmpty {
                            showRequiredText.toggle()
                        } else {
                            let newCategory = CategoryModel(id: UUID(),icon: addVModal.categoryImage, name: cleanUpSpacing(from: addVModal.categoryName), colorHex: addVModal.categoryColor.toHex() ?? "#FFFFFF",notes:   cleanUpSpacing(from: addVModal.categoryNote))
                            modelContext.insert(newCategory)
                            showRequiredText.toggle()
                            addVModal.categoryName = ""
                            addVModal.categoryNote = ""
                            addVModal.categoryImage = "house"
                            addVModal.categoryColor = .blue
                            addVModal.allSeletedCategories.append(newCategory)
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                    
                }
            }
        }
    }
}

struct SearchFiledView: View {
    @Binding var searchText: String
    var body: some View {
        HStack {
            TextField("Search icon", text: $searchText)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.leading)
            if !searchText.isEmpty {
                SettingSectionIconView(iconName:"eraser.line.dashed")
                    .onTapGesture { searchText = "" }
            }
        }
        .padding(.vertical, 8)
    }
}
struct CreateCatgoryView: View {
    @Bindable var addVModal:AddActivityModelView
    let image: String
    var showRequiredText: Bool
    @Binding var name: String
    @Binding var note: String
    var color: Color
    var body: some View {
        // Selected Categories
        HStack(spacing: AppConstants.Spacing.small) {
            LargeImageView(iconName: image,  color: getTextColor(for: color))
                .padding()
                .background(color)
                .cornerRadius(AppConstants.Sizes.cornerRadius)
            VStack(alignment: .leading) {
                TextField("Category name", text: $name)
                    .onChange(of: name) { oldValue, newValue in
                        addVModal.enforceTextFieldLimits(prefix: addVModal.categoryMaxCharacterLimit, textField: .categoryNameLimit)           // Enforces text field input limits
                    }
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .background(RoundedRectangle(cornerRadius: 10).stroke(showRequiredText ? Color.red : Color.clear, lineWidth: 2))
                    
                if showRequiredText {
                    MidStringView(title: "Field is required", color: .red)
                }
                TextField("Note (optional)", text: $note)
                    .onChange(of: name) { oldValue, newValue in
                        addVModal.enforceTextFieldLimits(prefix: addVModal.maxCharacterLimit, textField: .categoryNoteLimit)           // Enforces text field input limits
                    }
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
            }
            if !name.isEmpty {
                SettingSectionIconView(iconName:"eraser.line.dashed", color: .red)
                    .onTapGesture { name = "" }
            }
        }
    }
}
fileprivate struct AddButton: View {
    var color: Color
    let action: () -> Void
    var body: some View {
        Button {
            triggerVibration(for: .impactOccurred)
            action()
        } label: {
            
            SubHeaderTitleView(title: "Add", color: color)
        }
    }
}

//struct SFCategorySelectionView_Previews: PreviewProvider {
//    static var previews: some View {
//        SFCategorySelectionView(addVModal: AddActivityModelView(), modelContext: <#ModelContext#>)
//    }
//}

