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
        HStack(spacing: 0) {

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
        .padding(.vertical, 10)
        .background {
            RoundedRectangle(cornerRadius: 28)
                .fill(Color.white)
                .shadow(
                    color: Color.black.opacity(0.15),
                    radius: 12,
                    x: 0,
                    y: 5
                )
        }
        .overlay {
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color.appPurple.opacity(0.10), lineWidth: 1)
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 8)
    }

    private func tabButton(
        icon: String,
        title: String,
        index: Int
    ) -> some View {

        let isSelected = selectedTab == index

        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedTab = index
            }
        } label: {
            VStack(spacing: 5) {

                Image(systemName: icon)
                    .font(.system(size: 19, weight: .semibold))
                    .frame(width: 42, height: 30)
                    .background {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.appPurple.opacity(0.15))
                        }
                    }

                Text(title)
                    .font(.system(size: 10, weight: isSelected ? .bold : .medium))
            }
            .foregroundStyle(
                isSelected ? Color.appPurple : Color.gray
            )
            .frame(maxWidth: .infinity)
            .padding(.vertical, 5)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
