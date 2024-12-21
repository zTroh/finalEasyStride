//
//  OnBoardingBackgroundView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/16/24.
//

import SwiftUI

struct OnBoardingBackgroundView: View {
    @State var animate = false
      var size:CGFloat {CGFloat.random(in: 50...200)}
      var postion: CGFloat{CGFloat.random(in: -250...250)}
      let colors:[Color] = [.red,.green,.blue,.orange,.purple]
      
      var body: some View {
          ZStack {
              ForEach(0..<10){ _ in
                  Circle()
                      .fill(colors.randomElement()!.opacity(0.1))
                      .frame(width: size, height: size)
                      .offset(x: postion, y: postion)
                      .scaleEffect(animate ? scal() : 1)
              }
          }
          .frame(maxWidth: .infinity, maxHeight: .infinity)
          .edgesIgnoringSafeArea(.all)
          .drawingGroup()
          .onAppear {
              withAnimation(
                  .interpolatingSpring(stiffness: 0.25, damping: 0.25)
                      .repeatForever()
                      .delay(delay())
                      .speed(speed())
              ) {
                  animate = true
              }
          }
          
      }
      func delay() -> Double {
          Double.random(in: 0...2)
      }
      func speed() -> Double {
          Double.random(in: 0.05...1.0)
      }
      func scal() -> CGFloat {
          CGFloat.random(in: 0.1...2.0)
      }
}

#Preview {
    OnBoardingBackgroundView()
}
