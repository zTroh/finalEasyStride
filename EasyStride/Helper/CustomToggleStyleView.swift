//
//  CustomToggleStyleView.swift
//  ActivityCalendar
//
//  Created by oldManny on 8/25/24.
//

import SwiftUI
struct CustomToggleStyle: ToggleStyle {
    var onTintColor: UIColor
    var thumbColor: UIColor
    
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.label
            Spacer()
            CustomToggleSwitch(isOn: configuration.$isOn, onTintColor: onTintColor, thumbColor: thumbColor)
                .frame(width: 51, height: 31) // Standard size for UISwitch
                .padding(.leading, 10)
                .onTapGesture { configuration.isOn.toggle() }
        }
    }
}

struct CustomToggleSwitch: UIViewRepresentable {
    @Binding var isOn: Bool
    var onTintColor: UIColor
    var thumbColor: UIColor
    
    func makeUIView(context: Context) -> UISwitch {
        let toggle = UISwitch()
        toggle.addTarget(context.coordinator, action: #selector(Coordinator.didChangeValue(_:)), for: .valueChanged)
        return toggle
    }
    
    func updateUIView(_ uiView: UISwitch, context: Context) {
        uiView.isOn = isOn
        uiView.onTintColor = onTintColor
        uiView.thumbTintColor = thumbColor
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject {
        var parent: CustomToggleSwitch
        
        init(_ parent: CustomToggleSwitch) {
            self.parent = parent
        }
        
        @objc func didChangeValue(_ sender: UISwitch) {
            parent.isOn = sender.isOn
        }
    }
}
