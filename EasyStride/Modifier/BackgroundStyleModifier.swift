//
//  BackgroundStyleModifier.swift
//  ActivitiyCalendar
//
//  Created by oldManny on 7/20/24.
//

import SwiftUI
import Lottie

struct ClearActivityBackGround: ViewModifier {
    // MARK: - Properties
    var clear: Bool // The background color to apply    // MARK: - Body
    var color: Color
    /// Applies the modifier to the given content.
    /// - Parameter content: The view to modify.
    /// - Returns: A view expanded to full screen with the specified background color.
    func body(content: Content) -> some View {
        if clear {
            content
                .background(.ultraThinMaterial)
            
        } else {
            content
                .background(color)
            
        }
    }
}

struct ShadowModifier: ViewModifier {
    var radius: CGFloat
    var xy: CGFloat
    func body(content: Content) -> some View {
        content
            .shadow(color: .gray, radius: radius, x: -xy, y: -xy)
            .shadow(color: .black, radius: radius, x: xy, y: xy)
    }
}


// MARK: - Reusable Modifier
/// A view modifier for applying consistent background, corner radius, and overlay styles.
struct ActivityBackgroundWithOverlayModifier: ViewModifier {
    let resolvedColor: Color
    let cornerRadius: CGFloat
    let strokeColor: Color
    let strokeWidth: CGFloat
    var opacity: Double = 0.2 // Default opacity

    func body(content: Content) -> some View {
        content
            .padding(AppConstants.Spacing.small)
            .background(resolvedColor.opacity(opacity))
            .cornerRadius(cornerRadius)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(strokeColor, lineWidth: strokeWidth)
                    .allowsHitTesting(false)
            }
    }
}


struct CheckBoxWithLottieModifier: ViewModifier {
    let status: CompletionStatus
    @Binding var checkBoxSize: CGSize
    @Environment(MainViewModel.self)  var mainVModel: MainViewModel

    func body(content: Content) -> some View {
        content
            .colorMultiply(status == .complete ? .green : .white) // Change color based on status
            .overlay(Circle().stroke(Color.white, lineWidth: 2)) // Add a circular stroke
            .background(
                GeometryReader { geometry in
                    Color.clear
                        .onAppear {
                            checkBoxSize = geometry.size // Capture size dynamically
                        }
                }
            )
            .overlay {
                ZStack {
                    if status == .complete {
                        LottieView(animation: .named("CheckMark.json"))
                            .configure { lottieView in
                                lottieView.contentMode = .scaleToFill
                            }
                            .playbackMode(mainVModel.addCheckAnimation)
                            .animationDidFinish { _ in
                                mainVModel.addCheckAnimation = .paused
                            }
                            .frame(
                                width: checkBoxSize.width * 3, // Scale size dynamically
                                height: checkBoxSize.height * 3
                            )
                            .allowsHitTesting(false)
                    } else if status == .xmardown {
                        LottieView(animation: .named("xmarkdown.json"))
                            .configure { lottieView in
                                lottieView.contentMode = .scaleToFill
                            }
                            .playbackMode(mainVModel.addCheckAnimation)
                            .animationDidFinish { _ in
                                mainVModel.addCheckAnimation = .paused
                            }
                            .frame(
                                width: checkBoxSize.width * 1.5, // Scale size dynamically
                                height: checkBoxSize.height * 1.5
                            )
                            .allowsHitTesting(false)
                    }
                }
            }
    }
}
