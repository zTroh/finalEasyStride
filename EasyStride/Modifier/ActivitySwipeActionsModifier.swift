//
//  ActivitySwipeActionsModifier.swift
//  EasyStride
//
//  Created by Zlanny on 7/19/25.
//

import SwiftUI

struct ActivitySwipeActionsModifier: ViewModifier {
    let activity: ActivityTaskModel
    let settingVModel: SettingViewModel
    let deleteAction: () -> Void
    let editAction: () -> Void

    func body(content: Content) -> some View {
        content
            .swipeActions {
                Button(role: .destructive) {
                    withAnimation {
                        if settingVModel.inAppHaptics {
                            triggerVibration(for: .impactOccurred)
                        }
                        deleteAction()
                    }
                } label: {
                    VStack {
                        MainIconView(iconName: AppConstants.IconNames.trashCan)
                        DefaultTextView(title: "Delete")
                    }
                }

                Button {
                    withAnimation {
                        if settingVModel.inAppHaptics {
                            triggerVibration(for: .impactOccurred)
                        }
                        editAction()
                    }
                } label: {
                    VStack {
                        MainIconView(iconName: AppConstants.IconNames.edit)
                        DefaultTextView(title: "Edit")
                    }
                }
            }
    }
}
struct CategorySwipeActionsModifier: ViewModifier {
    let category: CategoryModel
    let settingVModel: SettingViewModel
    let deleteAction: (_ category: CategoryModel) -> Void
    let editAction: (_ category: CategoryModel) -> Void

    func body(content: Content) -> some View {
        content
            .swipeActions {
                Button(role: .destructive) {
                    withAnimation {
                        if settingVModel.inAppHaptics {
                            triggerVibration(for: .impactOccurred)
                        }
                        deleteAction(category)
                    }
                } label: {
                    MainIconView(iconName: AppConstants.IconNames.trashCan)
                }

                Button {
                    withAnimation {
                        if settingVModel.inAppHaptics {
                            triggerVibration(for: .impactOccurred)
                        }
                        editAction(category)
                    }
                } label: {
                    MainIconView(iconName: AppConstants.IconNames.edit)
                }
            }
    }
}

