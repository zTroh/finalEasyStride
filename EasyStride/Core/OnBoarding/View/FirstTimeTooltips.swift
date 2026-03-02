//
//  FirstTimeTooltips.swift
//  EasyStride
//
//  Created by Assistant on 11/15/25.
//

import SwiftUI

// MARK: - Tooltip Manager
/// Manages which tooltips have been shown to the user
@Observable
class TooltipManager {
    var hasSeenAddActivityTooltip = UserDefaults.standard.bool(forKey: "hasSeenAddActivityTooltip")
    var hasSeenStatusTooltip = UserDefaults.standard.bool(forKey: "hasSeenStatusTooltip")
    var hasSeenCategoryTooltip = UserDefaults.standard.bool(forKey: "hasSeenCategoryTooltip")
    
    func markTooltipAsSeen(_ key: String) {
        UserDefaults.standard.set(true, forKey: key)
        
        switch key {
        case "hasSeenAddActivityTooltip":
            hasSeenAddActivityTooltip = true
        case "hasSeenStatusTooltip":
            hasSeenStatusTooltip = true
        case "hasSeenCategoryTooltip":
            hasSeenCategoryTooltip = true
        default:
            break
        }
    }
    
    func resetAllTooltips() {
        UserDefaults.standard.set(false, forKey: "hasSeenAddActivityTooltip")
        UserDefaults.standard.set(false, forKey: "hasSeenStatusTooltip")
        UserDefaults.standard.set(false, forKey: "hasSeenCategoryTooltip")
        hasSeenAddActivityTooltip = false
        hasSeenStatusTooltip = false
        hasSeenCategoryTooltip = false
    }
}

// MARK: - Tooltip View
/// A reusable tooltip component with arrow
struct TooltipView: View {
    let message: String
    let arrowDirection: ArrowDirection
    let onDismiss: () -> Void
    
    @State private var isVisible = false
    
    enum ArrowDirection {
        case up, down, left, right
    }
    
    var body: some View {
        VStack(spacing: 0) {
            if arrowDirection == .down {
                arrowShape
                    .frame(width: 20, height: 10)
            }
            
            HStack {
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.leading)
                    .padding()
                
                Button {
                    withAnimation {
                        onDismiss()
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.white.opacity(0.8))
                }
                .padding(.trailing)
            }
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.blue)
            )
            
            if arrowDirection == .up {
                arrowShape
                    .frame(width: 20, height: 10)
            }
        }
        .shadow(radius: 8)
        .scaleEffect(isVisible ? 1 : 0.8)
        .opacity(isVisible ? 1 : 0)
        .onAppear {
            withAnimation(.spring(response: 0.4)) {
                isVisible = true
            }
        }
    }
    
    private var arrowShape: some View {
        Triangle()
            .fill(Color.blue)
            .rotationEffect(.degrees(arrowDirection == .up ? 0 : 180))
    }
}

// MARK: - Triangle Shape for Arrow
struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Specific Tooltip Overlays

/// Tooltip for the add activity button
struct AddActivityTooltip: View {
    @Binding var isVisible: Bool
    let onDismiss: () -> Void
    
    var body: some View {
        if isVisible {
            VStack {
                Spacer()
                
                HStack {
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 10) {
                        TooltipView(
                            message: "Tap here to add your first activity! Try creating a routine or reminder.",
                            arrowDirection: .down,
                            onDismiss: {
                                isVisible = false
                                onDismiss()
                            }
                        )
                        .frame(maxWidth: 280)
                        .padding(.bottom, 70) // Adjust based on button position
                        .padding(.trailing, 20)
                    }
                }
            }
            .allowsHitTesting(true)
            .transition(.opacity.combined(with: .scale))
        }
    }
}

/// Tooltip for status indicators
struct StatusIndicatorTooltip: View {
    @Binding var isVisible: Bool
    let onDismiss: () -> Void
    
    var body: some View {
        if isVisible {
            VStack {
                VStack(spacing: 10) {
                    TooltipView(
                        message: "Mark your daily progress:\n✓ = All done\n= = Some done\n✕ = None done",
                        arrowDirection: .up,
                        onDismiss: {
                            isVisible = false
                            onDismiss()
                        }
                    )
                    .frame(maxWidth: 300)
                    .padding(.top, 20)
                }
                
                Spacer()
            }
            .allowsHitTesting(true)
            .transition(.opacity.combined(with: .scale))
        }
    }
}

/// Tooltip for categories
struct CategoryTooltip: View {
    @Binding var isVisible: Bool
    let onDismiss: () -> Void
    
    var body: some View {
        if isVisible {
            VStack {
                HStack {
                    VStack(alignment: .leading, spacing: 10) {
                        TooltipView(
                            message: "Tap the + button to create custom categories and organize your activities.",
                            arrowDirection: .down,
                            onDismiss: {
                                isVisible = false
                                onDismiss()
                            }
                        )
                        .frame(maxWidth: 280)
                        .padding(.leading, 20)
                    }
                    
                    Spacer()
                }
                .padding(.top, 140) // Adjust based on category section position
                
                Spacer()
            }
            .allowsHitTesting(true)
            .transition(.opacity.combined(with: .scale))
        }
    }
}

// MARK: - View Modifiers

struct TooltipModifier: ViewModifier {
    @State private var tooltipManager = TooltipManager()
    @State private var showAddActivityTooltip = false
    @State private var showStatusTooltip = false
    
    let tooltipType: TooltipType
    
    enum TooltipType {
        case addActivity
        case statusIndicator
        case category
    }
    
    func body(content: Content) -> some View {
        content
            .overlay {
                switch tooltipType {
                case .addActivity:
                    AddActivityTooltip(
                        isVisible: $showAddActivityTooltip,
                        onDismiss: {
                            tooltipManager.markTooltipAsSeen("hasSeenAddActivityTooltip")
                        }
                    )
                case .statusIndicator:
                    StatusIndicatorTooltip(
                        isVisible: $showStatusTooltip,
                        onDismiss: {
                            tooltipManager.markTooltipAsSeen("hasSeenStatusTooltip")
                        }
                    )
                case .category:
                    EmptyView() // Category tooltip handled separately
                }
            }
            .onAppear {
                // Show tooltip after a brief delay if not seen before
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    switch tooltipType {
                    case .addActivity:
                        if !tooltipManager.hasSeenAddActivityTooltip {
                            withAnimation {
                                showAddActivityTooltip = true
                            }
                        }
                    case .statusIndicator:
                        if !tooltipManager.hasSeenStatusTooltip {
                            withAnimation {
                                showStatusTooltip = true
                            }
                        }
                    case .category:
                        break
                    }
                }
            }
    }
}

// MARK: - View Extension
extension View {
    /// Adds a first-time tooltip to guide users
    func firstTimeTooltip(_ type: TooltipModifier.TooltipType) -> some View {
        self.modifier(TooltipModifier(tooltipType: type))
    }
}

// MARK: - Usage Examples
/*
 
 EXAMPLE 1: Add to HomeView for the + button
 
 HomeView()
     .firstTimeTooltip(.addActivity)
 
 
 EXAMPLE 2: Add to status indicator section
 
 YourStatusView()
     .firstTimeTooltip(.statusIndicator)
 
 
 EXAMPLE 3: Manual control with TooltipManager
 
 struct MyView: View {
     @State private var tooltipManager = TooltipManager()
     
     var body: some View {
         // ... your content
         
         Button("Reset Tooltips (Debug)") {
             tooltipManager.resetAllTooltips()
         }
     }
 }
 
 */

// MARK: - Preview
#Preview("Add Activity Tooltip") {
    ZStack {
        Color.gray.opacity(0.2)
            .ignoresSafeArea()
        
        VStack {
            Spacer()
            HStack {
                Spacer()
                Circle()
                    .fill(.blue)
                    .frame(width: 56, height: 56)
                    .padding()
            }
        }
        
        AddActivityTooltip(
            isVisible: .constant(true),
            onDismiss: {}
        )
    }
}

#Preview("Status Tooltip") {
    ZStack {
        Color.gray.opacity(0.2)
            .ignoresSafeArea()
        
        StatusIndicatorTooltip(
            isVisible: .constant(true),
            onDismiss: {}
        )
    }
}
