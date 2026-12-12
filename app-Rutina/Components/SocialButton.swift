//
//  SocialButton.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//

import SwiftUI

struct SocialButton: View {

    let title: String
    let icon: String

    var body: some View {

        Button {

        } label: {

            HStack(spacing: 12) {

                Image(systemName: icon)
                    .font(.system(size: 23))

                Text(title)
                    .font(.system(size: 17, weight: .medium))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(.black)
            .clipShape(
                RoundedRectangle(cornerRadius: 14)
            )
        }
    }
}
