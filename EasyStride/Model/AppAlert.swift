//
//  AppAlert.swift
//  EasyStride
//
//  Created by Zlanny on 4/20/25.
//

import Foundation
/// Represents the structure and behavior of a reusable alert.
struct AppAlert: Identifiable {
    var id = UUID()
    var title: String
    var message: String
    var cancelText: String = "Cancel"
    var actionText: String? = nil
    var action: (() -> Void)? = nil
}
