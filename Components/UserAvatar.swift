//
//  UserAvatar.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//


import SwiftUI

struct UserAvatar: View {
    let imageName: String

    var body: some View {
        Group {
            if imageName == "person.circle.fill" {
                Image(systemName: imageName)
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(.gray)
            } else {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
            }
        }
        .frame(width: 50, height: 50)
        .clipShape(Circle())
    }
}

