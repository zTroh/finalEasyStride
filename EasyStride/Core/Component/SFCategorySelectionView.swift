import SwiftUI

struct SFCategorySelectionView: View {
    // State to track selected symbols
    @State private var searchText: String = ""
    @Binding var name: String
    @Binding var image: String
    @Environment(\.presentationMode) var presentationMode
    @State private var showRequiredText = false
    @Binding var categoryColor: Color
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
                    CreateCatgoryView(image: image, showRequiredText: showRequiredText, name: $name, color: categoryColor)
                }
                GroupBox {
                    HStack {
                        ColorPicker(selection: $categoryColor) {
                            HStack {
                                SettingSectionIconView(iconName: AppConstants.IconNames.paintbrush)
                                MidStringView(title: "Color")
                            }
                        }
                        SelectColorView(color: $categoryColor)
                    }
                }
                GroupBox {
                    CategoryIconsView(filteredSymbols: filteredSymbols, image: $image, color: categoryColor){ name in
                        image = name
                    }
                }
                .navigationTitle("Create Categories")
            }
            .padding()
            .navigationTitle("Today Tasks")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    AddButton(iconName: name){
                        if name.isEmpty {
                            showRequiredText.toggle()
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
    let image: String
    var showRequiredText: Bool
    @Binding var name: String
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
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .background(RoundedRectangle(cornerRadius: 10).stroke(showRequiredText ? Color.red : Color.clear, lineWidth: 2))
                if showRequiredText {
                    MidStringView(title: "Field is required", color: .red)
                        
                }
            }
            if !name.isEmpty {
                SettingSectionIconView(iconName:"eraser.line.dashed", color: .red)
                    .onTapGesture { name = "" }
            }
        }
    }
}
fileprivate struct AddButton: View {
    let iconName: String
    let action: () -> Void
    var body: some View {
        Button {
            action()
        } label: {
            SubTextView(title: "Add")
        }
    }
}

struct SFCategorySelectionView_Previews: PreviewProvider {
    static var previews: some View {
        SFCategorySelectionView(name: .constant("previews"), image: .constant(AppConstants.IconNames.sfSymbols.randomElement() ?? ""), categoryColor: .constant(Color.random))
    }
}

