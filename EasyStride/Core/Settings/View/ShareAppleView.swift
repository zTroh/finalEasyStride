//
//  ShareAppleView.swift
//  ActivityCalendar
//
//  Created by oldManny on 8/25/24.
//

//import SwiftUI
//import UIKit
//
//struct ShareAppView: View {
//    var body: some View {
//        VStack {
//            Text("Share this app with your friends!")
//                .font(.headline)
//                .padding()
//
//            Button(action: shareApp) {
//                Label("Share App", systemImage: "square.and.arrow.up")
//                    .font(.title2)
//                    .padding()
//                    .background(Color.blue)
//                    .foregroundColor(.white)
//                    .cornerRadius(10)
//            }
//            .padding()
//        }
//    }
//
//    private func shareApp() {
//        guard let url = URL(string: "https://yourappurl.com") else { return }
//        let activityViewController = UIActivityViewController(activityItems: [url], applicationActivities: nil)
//        UIApplication.shared.windows.first?.rootViewController?.present(activityViewController, animated: true, completion: nil)
//    }
//}
//
//struct ShareAppView_Previews: PreviewProvider {
//    static var previews: some View {
//        ShareAppView()
//    }
//}
