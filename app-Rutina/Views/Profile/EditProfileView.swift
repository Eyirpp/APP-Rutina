//
//  EditProfileView.swift
//  app-Rutina
//
//  Created by Alumno on 31/10/26.
//



import SwiftUI

struct EditProfileView: View {
    @Environment(\.dismiss) private var dismiss

    @Binding var nombre: String
    @Binding var correo: String

    @State private var nuevoNombre = ""
    @State private var nuevoCorreo = ""
    @State private var mostrarError = false
    @State private var mensajeError = ""

    var body: some View {
        ZStack {
            Color.appPurple
                .ignoresSafeArea()

            VStack(spacing: 25) {
                Text("Editar perfil")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Nombre")
                        .foregroundStyle(.white)
                        .fontWeight(.semibold)

                    TextField("Nombre", text: $nuevoNombre)
                        .padding()
                        .background(.white)
                        .cornerRadius(12)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Correo electrónico")
                        .foregroundStyle(.white)
                        .fontWeight(.semibold)

                    TextField("Correo", text: $nuevoCorreo)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding()
                        .background(.white)
                        .cornerRadius(12)
                }

                Button("Guardar cambios") {
                    guardarCambios()
                }
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(.black.opacity(0.5))
                .cornerRadius(12)

                Spacer()
            }
            .padding()
        }
        .onAppear {
            nuevoNombre = nombre
            nuevoCorreo = correo
        }
        .alert("Revisa tus datos", isPresented: $mostrarError) {
            Button("Aceptar", role: .cancel) { }
        } message: {
            Text(mensajeError)
        }
    }

    private func guardarCambios() {
        let nombreLimpio = nuevoNombre.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let correoLimpio = nuevoCorreo.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !nombreLimpio.isEmpty else {
            mensajeError = "Debes ingresar tu nombre."
            mostrarError = true
            return
        }

        guard correoLimpio.contains("@"),
              correoLimpio.contains("."),
              !correoLimpio.contains(" ") else {
            mensajeError = "Ingresa un correo electrónico válido."
            mostrarError = true
            return
        }

        nombre = nombreLimpio
        correo = correoLimpio

        dismiss()
    }
}
