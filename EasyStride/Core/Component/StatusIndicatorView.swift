//
//  StatusIndicatorView.swift
//  EasyStride
//
//  Created by Zlanny on 1/2/25.
//

import SwiftUI

// MARK: - StatusIndicator
/// A reusable component for displaying a status indicator.
struct StatusIndicatorView: View {
    let color: Color
    
    var body: some View {
          RoundedRectangle(cornerRadius: AppConstants.Sizes.cornerRadius)
              .fill(color)
              .frame(width: 5)
              .overlay(
                RoundedRectangle(cornerRadius: AppConstants.Sizes.cornerRadius)
                    .stroke(style: StrokeStyle(lineWidth: 0.5))
              )
      }
}

#Preview {
    StatusIndicatorView(color: .white)
}
