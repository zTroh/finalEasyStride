//  Created by oldManny on 8/20/24.
//

import SwiftUI

// MARK: - View Extensions
/// Extension to enhance the functionality of `View` with custom modifiers.
extension View {

    func customNavigationBarColor(titleColor: UIColor) -> some View {
        self.modifier(CustomNavigationBarModifier(titleColor: titleColor))
    }

    func optionalTextWeight(bold: Bool, baseFontSize: CGFloat, sizeMultiplier: CGFloat, maxFontSize: CGFloat) -> some View {
        self.modifier(OptionalTextWeight(bold: bold, baseFontSize: baseFontSize, sizeMultiplier: sizeMultiplier, maxFontSize: maxFontSize))
    }
    // A convenience extension to apply corner radius to specific corners
        func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
            clipShape(RoundedCorner(radius: radius, corners: corners))
        }
    func clearActivityBackGround(clear: Bool, color: Color) -> some View {
        self.modifier(ClearActivityBackGround(clear: clear, color: color))
    }
    func shadowModifier(radius: CGFloat, xy: CGFloat) -> some View {
        self.modifier(ShadowModifier(radius: radius, xy: xy))
    }
    func customButtonStyle(color: Color?, backGroundColor: Color?) -> some View {
        self.modifier(CustomButtonModifier(color: color, backGroundColor: backGroundColor))
        }
}
