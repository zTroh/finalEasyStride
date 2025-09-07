//
//  StoreKitEnums.swift
//  EasyStride
//
//  Created by Zlanny on 9/7/25.
//

import SwiftUI
import StoreKit

enum ReviewRequester {
    /// Replace this with your real App Store app ID
    private static let appID = "0000000000" // e.g., "1234567890"

    /// Try to show the in-app rating prompt; if not available, open App Store review page.
    @MainActor
    static func requestReviewOrOpenStore() {
        // 1) Attempt in-app prompt (Apple decides if/when it shows)
        if let windowScene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }) {

            if #available(iOS 18.0, *) {
                // New API in iOS 18
                AppStore.requestReview(in: windowScene)
            } else {
                // Fallback for earlier iOS versions
                SKStoreReviewController.requestReview(in: windowScene)
            }
        }

        // 2) Also prepare a fallback to the review page (use small delay so it doesn’t race the prompt)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000) // 0.6s
            let urlStr = "itms-apps://itunes.apple.com/app/id\(appID)?action=write-review"
            if let url = URL(string: urlStr) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }
    }
}
