//
//  ReusableAlertModifier.swift
//  EasyStride
//
//  Created by Zlanny on 4/20/25.
//

import SwiftUI

struct ReusableAlertModifier: ViewModifier {
    @Binding var alert: AppAlert?

    func body(content: Content) -> some View {
        content
            .alert(item: $alert) { current in
                if let actionText = current.actionText {
                    return Alert(
                        title: Text(current.title),
                        message: Text(current.message),
                        primaryButton: .default(Text(actionText)) {
                            // 💡 This is important: call `current.action?()` here
                            current.action?()
                        },
                        secondaryButton: .cancel(Text(current.cancelText))
                    )
                } else {
                    return Alert(
                        title: Text(current.title),
                        message: Text(current.message),
                        dismissButton: .cancel(Text(current.cancelText))
                    )
                }
            }

    }
}
