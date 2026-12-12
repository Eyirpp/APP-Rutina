//
//  SettingsView.swift
//  app-Rutina
//
//  Created by Alumno on 5/12/26.
//


import SwiftUI

struct SettingsView: View {

    @AppStorage("authToken") private var authToken = ""
    @AppStorage("userId") private var userID = ""
    @AppStorage("userEmail") private var correo = ""

    @State private var mostrarConfirmacion = false

    var body: some View {

        ZStack {
            Color.appPurple
                .ignoresSafeArea()

            VStack(spacing: 20) {

                Text("Configuración y seguridad")
                    .font(.system(size: 27, weight: .bold))
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity, alignment: .leading)

                // CUENTA
                VStack(alignment: .leading, spacing: 14) {

                    Label("Mi cuenta", systemImage: "person.circle.fill")
                        .font(.headline)
                        .foregroundStyle(.purple)

                    Text("Correo electrónico")
                        .font(.subheadline)
                        .foregroundStyle(.gray)

                    Text(correo.isEmpty ? "No disponible" : correo)
                        .font(.body)
                        .foregroundStyle(.black)

                    Divider()

                    Text("ID de usuario")
                        .font(.subheadline)
                        .foregroundStyle(.gray)

                    Text(userID.isEmpty ? "No disponible" : userID)
                        .font(.caption)
                        .foregroundStyle(.black)
                        .textSelection(.enabled)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 18))

                // SEGURIDAD
                VStack(alignment: .leading, spacing: 14) {

                    Label("Seguridad", systemImage: "lock.fill")
                        .font(.headline)
                        .foregroundStyle(.purple)

                    Button {
                        mostrarConfirmacion = true
                    } label: {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Cerrar sesión")
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.red)
                        .padding(.vertical, 8)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 18))

                Spacer()

                Text("Quick Burn")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)

                Text("Versión 1.0")
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.8))
            }
            .padding(20)
        }
        .navigationTitle("Configuración")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            "¿Quieres cerrar sesión?",
            isPresented: $mostrarConfirmacion,
            titleVisibility: .visible
        ) {
            Button("Cerrar sesión", role: .destructive) {
                authToken = ""
                userID = ""
                correo = ""
            }

            Button("Cancelar", role: .cancel) { }
        } message: {
            Text("Tendrás que iniciar sesión nuevamente para entrar a Quick Burn.")
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
