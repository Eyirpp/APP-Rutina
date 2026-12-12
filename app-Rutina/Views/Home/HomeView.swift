//
//  HomeView.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//



import SwiftUI

struct HomeView: View {

    @State private var selectedTab = 0
    @AppStorage("authToken") private var authToken = ""

    var body: some View {

        NavigationStack {

            if authToken.isEmpty {

                LoginView()

            } else {

                ZStack {
                    Color.appPurple
                        .ignoresSafeArea()

                    VStack(spacing: 0) {

                        Group {
                            switch selectedTab {

                            case 0:
                                CommunityView()

                            case 1:
                                ChallengesView()

                            case 2:
                                RankingView()

                            case 3:
                                ProfileView()

                            default:
                                CommunityView()
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(maxHeight: .infinity)

                        BottomTabBar(
                            selectedTab: $selectedTab
                        )
                    }
                }
                .ignoresSafeArea(edges: .bottom)
            }
        }
    }
}

#Preview {
    HomeView()
}
