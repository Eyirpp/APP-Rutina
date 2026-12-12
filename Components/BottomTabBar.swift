//
//  BottomTabBar.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//


import SwiftUI

struct BottomTabBar: View {

    @Binding var selectedTab: Int

    var body: some View {

        HStack {
            tabButton(
                icon: "house.fill",
                title: "Inicio",
                index: 0
            )

            tabButton(
                icon: "flame.fill",
                title: "Retos",
                index: 1
            )

            tabButton(
                icon: "trophy.fill",
                title: "Ranking",
                index: 2
            )

            tabButton(
                icon: "person.fill",
                title: "Perfil",
                index: 3
            )
        }
        .padding(.horizontal, 10)
        .frame(height: 65)
        .background(Color.white)
    }

    private func tabButton(
        icon: String,
        title: String,
        index: Int
    ) -> some View {

        Button {
            selectedTab = index
        } label: {

            VStack(spacing: 4) {

                Image(systemName: icon)
                    .font(.system(size: 20))

                Text(title)
                    .font(.system(size: 10))
            }
            .foregroundStyle(
                selectedTab == index
                ? Color.appPurple
                : Color.gray
            )
            .frame(maxWidth: .infinity)
        }
    }
}
