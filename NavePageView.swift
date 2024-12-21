//
//  MainView.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 11/16/24.
//

import SwiftUI

enum NagivationPage: String, CaseIterable {
    case week = "week"
    case month = "month"
}

struct NavePageView: View {
    @Binding  var navPage: NagivationPage
    @Namespace private var nameSpace
    var body: some View {
            HStack(spacing: AppConstants.Spacing.medium) {
                ForEach(NagivationPage.allCases, id:\.rawValue){ page in
                    Button{
                        withAnimation {
                            navPage = page
                        }
                    } label: {
                        VStack(spacing: AppConstants.Spacing.small) {
                            createButton(title: page.rawValue.capitalized, page: page)
                            if page == navPage {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color(AppConstants.Colors.appMain))
                                    .frame(width: 50, height: 2)
                                    .matchedTransitionSource(id: "navPage", in: nameSpace)
                            } else {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.clear)
                                    .frame(width: 50, height: 2)
                                    .matchedTransitionSource(id: "navPage", in: nameSpace)
                            }
                        }
                    }
                }
            }
            .padding(.bottom)
    }
    func createButton(title: String, page: NagivationPage) -> some View {
        VStack {
            HeaderTitleView(title: title,color: page == navPage ? Color(AppConstants.Colors.appMain) : Color.white, bold: true)
        }
    }
}

#Preview {
    NavePageView(navPage: .constant(.week))
}
