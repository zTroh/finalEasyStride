//
//  AddActivityCellView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/7/24.
//
import SwiftUI
// MARK: - ActivityCellView
/// A view that represents a single activity cell with swipeable actions and dynamic content display.
struct AddActivityCellView: View {
    let activity: ActivityTaskModel // The activity associated with this cell
    let activeDelete: Bool
    let smallImage: Bool
    let clear: Bool
    // Computed property to group and sort the objects by day
    @State private var randomColor = Color.clear
    
    // MARK: - Body
    var body: some View {
        VStack {
            VStack(spacing: AppConstants.Spacing.small) {
                ActivityEmojiImageView(title:  activity.activityText, smallImage: smallImage, color: getTextColor(for: randomColor))
                    .shadow(color: .black.opacity(0.4), radius: 2 , x: 5, y: 5)
//                Icon(title: Date().formatHourMinute(), time: true)
            }
            .padding()
            .clearActivityBackGround(clear: clear, color: Color(hex: activity.colorHex) ?? randomColor)
            if activeDelete  {
                DeleteIconView()
                    .padding(.bottom)
                
            }
        }
        .background(clear ? Color.clear : Color.red)
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        .onAppear {
            randomColor = Color.random
        }
    }
}

fileprivate struct Icon: View {
    let title: String
    var time: Bool?
    let color: Color? = Color.white
    var body: some View {
        ScalableTextView(bold: true, text: title, baseFontSize: 16, sizeMultiplier: 1.0, maxFontSize: 20)
    }
}

//#Preview {
//    let activity = ActivityEmoji(name: "🏋🏿‍♂️")
//    AddActivityCellView(activity: activity, activeDelete: false, smallImage: false, clear: true)
//}
