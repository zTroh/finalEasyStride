//
//  CustomNavigationTitleModifier.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 9/21/24.
//


import SwiftUI

struct CustomNavigationBarModifier: ViewModifier {
    var titleColor: UIColor
    
    init(titleColor: UIColor) {
        self.titleColor = titleColor
        let coloredAppearance = UINavigationBarAppearance()
        
        // Set the title color for large titles
        coloredAppearance.largeTitleTextAttributes = [.foregroundColor: titleColor]
        
        // Set the title color for inline and automatic titles
        coloredAppearance.titleTextAttributes = [.foregroundColor: titleColor]
        
        // Apply the appearance settings
        UINavigationBar.appearance().standardAppearance = coloredAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = coloredAppearance
        UINavigationBar.appearance().compactAppearance = coloredAppearance
    }
    
    func body(content: Content) -> some View {
        content
    }
}


struct EnableSwipeBackModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                SwipeBackEnabler()
            )
    }
}
