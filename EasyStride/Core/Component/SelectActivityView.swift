//
//  SelectActivityView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//
//
//  SelectActivityView.swift
//  EasyStride
//
//  Created by [Your Name] on [Today's Date].
//

import SwiftUI
//import MCEmojiPicker

/// A view for selecting an activity by either choosing an emoji or entering a title.
struct SelectActivityView: View {
	// MARK: - Bindings\
	/// The binding to the title of the selected activity.
	@Binding var title: String

	// MARK: - State
	var vModel: AddActivityModelView
	var color: Color = .white
	/// Tracks whether the emoji picker is currently presented.
	@State private var isPresented = false
	@FocusState private var isTextFieldFocused: Bool // For managing focus

	// MARK: - Body
	var body: some View {
		HStack {
			TextField(text: $title) {
				Text("\(vModel.taskType == .reminder ? "Set a reminder" : vModel.taskType == .routine ? "Establish a consistent routine" : "Spontaneous activity") \(vModel.taskType == .today ? "you completed today" : "")")
			}
			.tint(color)
			.frame(maxWidth: .infinity, maxHeight: 50)
			.focused($isTextFieldFocused)
			.textFieldStyle(OutlinedTextFieldStyle())
			.onChange(of: title) { oldValue, newValue in
				vModel.enforceTextFieldLimits(prefix: vModel.maxCharacterLimit, textField: .activityStringLimit)           // Enforces text field input limits
			}
			if !vModel.activityString.isEmpty {
				MainIconView(iconName:AppConstants.IconNames.eraser, color: color)
					.onTapGesture { vModel.activityString = "" }
			}
		}
		.onAppear {
			// Automatically focus the text field when the view appears
			DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
				isTextFieldFocused = true
			}
		}


	}
}

// MARK: - Preview
#Preview {
	SelectActivityView(
		title: .constant(""), vModel: AddActivityModelView()                 // Example title binding
	)
}

struct SelectStepperNumber: View {
	// MARK: - Bindings\
	/// The binding to the title of the selected activity.
	@Binding var title: String?

    private var nonOptionalTitle: Binding<String> {
        Binding<String>(
            get: { title ?? "" },
            set: { newValue in title = newValue.isEmpty ? nil : newValue }
        )
    }

	// MARK: - State
	var vModel: AddActivityModelView
	var color: Color = .white

	// MARK: - Body
	var body: some View {
		HStack {
			TextField(text: nonOptionalTitle) {
				Text("Name of stepper")
			}
			.tint(color)
			.frame(maxWidth: .infinity, maxHeight: 50)
			.textFieldStyle(OutlinedTextFieldStyle())
			.onChange(of: title) {
				oldValue,
				newValue in
				vModel
					.enforceTextFieldLimits(
						prefix: vModel.maxCounterLimit,
						textField: .counterLimit
					)           // Enforces text field input limits
			}
			if let name = title, !name.isEmpty {
				MainIconView(iconName: AppConstants.IconNames.eraser, color: color)
					.onTapGesture { title = nil }
			}
		}

	}
}

