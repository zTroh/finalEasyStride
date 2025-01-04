//
//  OutlinedTextFieldStyle.swift
//  EasyStride
//
//  Created by Zlanny on 1/4/25.
//

import SwiftUI

struct OutlinedTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
          configuration
              .padding(.vertical, 8)
              .background(
                  VStack {
                      Spacer()
                      Color(UIColor.systemGray4)
                          .frame(height: 2)
                  }
              )
      }
}

