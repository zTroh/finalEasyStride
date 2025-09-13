//  Created by oldManny on 8/20/24.
//

import SwiftUI
import Lottie

// MARK: - View Extensions
/// Extension to enhance the functionality of `View` with custom modifiers.
extension View {
    
    func customNavigationBarColor(titleColor: UIColor) -> some View {
        self.modifier(CustomNavigationBarModifier(titleColor: titleColor))
    }
    
    // A convenience extension to apply corner radius to specific corners
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
    
    func customButtonStyle(color: Color?, backGroundColor: Color?) -> some View {
        self.modifier(CustomButtonModifier(color: color, backGroundColor: backGroundColor))
    }
    
    // MARK: - View Extension
    /// Adds a `.backgroundWithOverlay` modifier to `View`.
    func activityBackgroundWithOverlay(
        resolvedColor: Color,
        cornerRadius: CGFloat = AppConstants.Sizes.cornerRadius,
        strokeColor: Color,
        strokeWidth: CGFloat = 1,
        opacity: Double
    ) -> some View {
        modifier(
            ActivityBackgroundWithOverlayModifier(
                resolvedColor: resolvedColor,
                cornerRadius: cornerRadius,
                strokeColor: strokeColor,
                strokeWidth: strokeWidth,
                opacity: opacity
            )
        )
    }
    
    func customBottomSheet<Content: View>(
        isPresented: Binding<Bool>,
        selectedDay: Binding<EasyStride?>,
        title: String? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        self.overlay(
            CustomBottomSheet(isPresented: isPresented,selectedDay: selectedDay, title: title, content: content)
        )
    }
    
    func enableSwipeBack() -> some View {
        self.modifier(EnableSwipeBackModifier())
    }
    
    /// Presents a customizable alert with optional action button.
    func reusableAlert(_ alert: Binding<AppAlert?>) -> some View {
        self.modifier(ReusableAlertModifier(alert: alert))
    }
    
    
    func activitySwipeActions(
        activity: ActivityTaskModel,
        settingVModel: SettingViewModel,
        deleteAction: @escaping () -> Void,
        editAction: @escaping () -> Void
    ) -> some View {
        self.modifier(ActivitySwipeActionsModifier(
            activity: activity,
            settingVModel: settingVModel,
            deleteAction: deleteAction,
            editAction: editAction
        ))
    }
    
    func cateogrySwipeActions(
        category: CategoryModel,
        settingVModel: SettingViewModel,
        deleteAction: @escaping (_ category: CategoryModel) -> Void,
        editAction: @escaping (_ category: CategoryModel) -> Void
    ) -> some View {
        self.modifier(CategorySwipeActionsModifier(
            category: category,
            settingVModel: settingVModel,
            deleteAction: deleteAction,
            editAction: editAction
        ))
    }
    
	@ViewBuilder
	func applyButtonStyle(tint: Color) -> some View {
			// Fallback for earlier iOS versions
			self.buttonStyle(.borderedProminent)
				.tint(tint)
				.clipShape(Capsule())

	}
}
