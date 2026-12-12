//
//  AppTextField.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//  Especialmente útil para pantallas de Login y Register.

import SwiftUI

struct AppTextField: View {

    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false

    var body: some View {

        Group {
            if isSecure {

                SecureField(placeholder, text: $text)

            } else {

                TextField(placeholder, text: $text)
                    .autocorrectionDisabled()
            }
        }
        .font(.system(size: 17))
        .padding(.horizontal, 20)
        .frame(height: 58)
        .background(.white)
        .foregroundStyle(.black)
        .clipShape(
            RoundedRectangle(cornerRadius: 13)
        )
    }
}
