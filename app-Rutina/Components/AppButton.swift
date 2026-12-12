//
//  AppButton.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//

import SwiftUI

struct AppButton: View {

    let title: String
    let action: () -> Void

    var body: some View {

        Button(action: action) {

            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(.white)
                .clipShape(
                    RoundedRectangle(cornerRadius: 14)
                )
        }
    }
}
