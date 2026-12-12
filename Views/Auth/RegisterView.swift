//
//  RegisterView.swift
//  app-Rutina
//
//  Created by Alumno on 19/09/26.
//


import SwiftUI

struct RegisterView: View {

    @State private var correo = ""
    @State private var contrasena = ""

    @State private var cargando = false
    @State private var mostrarAlerta = false
    @State private var tituloAlerta = ""
    @State private var mensajeAlerta = ""

    var body: some View {

        GeometryReader { geometry in

            let ancho = min(geometry.size.width - 40, 360)

            ZStack {

                // FONDO
                Image("parahizo")
                    .resizable()
                    .scaledToFill()
                    .frame(
                        width: geometry.size.width,
                        height: geometry.size.height
                    )
                    .clipped()
                    .ignoresSafeArea()

                Color.black.opacity(0.08)
                    .ignoresSafeArea()

                VStack(spacing: 0) {

                    // TÍTULO
                    Text("Quick burn")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 45)

                    Spacer()

                    // ENCABEZADO
                    VStack(spacing: 8) {

                        Text("Crear cuenta")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(.white)

                        Text("Introduce tu correo electrónico para registrarte")
                            .font(.system(size: 17))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                            .frame(width: ancho)
                    }

                    // CAMPOS
                    VStack(spacing: 14) {

                        TextField("email@domain.com", text: $correo)
                            .font(.system(size: 17))
                            .padding(.horizontal, 20)
                            .frame(width: ancho, height: 58)
                            .background(Color.white)
                            .clipShape(
                                RoundedRectangle(cornerRadius: 13)
                            )

                        SecureField("Contraseña", text: $contrasena)
                            .font(.system(size: 17))
                            .padding(.horizontal, 20)
                            .frame(width: ancho, height: 58)
                            .background(Color.white)
                            .clipShape(
                                RoundedRectangle(cornerRadius: 13)
                            )
                    }
                    .padding(.top, 28)

                    // BOTÓN CREAR CUENTA
                    Button {

                        Task {
                            await registrarUsuario()
                        }

                    } label: {

                        HStack {

                            if cargando {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("Crear cuenta")
                                    .font(.system(size: 18, weight: .bold))
                            }
                        }
                        .foregroundStyle(.white)
                        .frame(width: ancho, height: 58)
                        .background(Color.black)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 13)
                        )
                    }
                    .disabled(
                        cargando ||
                        correo.trimmingCharacters(in: .whitespaces).isEmpty ||
                        contrasena.isEmpty
                    )
                    .opacity(cargando ? 0.6 : 1)
                    .padding(.top, 22)

                    // SEPARADOR
                    HStack(spacing: 12) {

                        Rectangle()
                            .fill(Color.white)
                            .frame(height: 1)

                        Text("o")
                            .foregroundStyle(.white)

                        Rectangle()
                            .fill(Color.white)
                            .frame(height: 1)
                    }
                    .frame(width: ancho)
                    .padding(.top, 25)

                    // GOOGLE
                    Button {
                        // Integración pendiente
                    } label: {

                        HStack(spacing: 12) {

                            Image(systemName: "g.circle.fill")
                                .font(.system(size: 25))
                                .foregroundStyle(.white)

                            Text("Continuar con Google")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundStyle(.white)
                        }
                        .frame(width: ancho, height: 58)
                        .background(Color.black)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 13)
                        )
                    }
                    .padding(.top, 20)

                    // APPLE
                    Button {
                        // Integración pendiente
                    } label: {

                        HStack(spacing: 12) {

                            Image(systemName: "apple.logo")
                                .font(.system(size: 24))
                                .foregroundStyle(.white)

                            Text("Continuar con Apple")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundStyle(.white)
                        }
                        .frame(width: ancho, height: 58)
                        .background(Color.black)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 13)
                        )
                    }
                    .padding(.top, 12)

                    // TÉRMINOS
                    Text("Al hacer clic en continuar, aceptas nuestros términos de Servicio y nuestra Política de Privacidad")
                        .font(.system(size: 13))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .frame(width: ancho)
                        .padding(.top, 22)

                    // IR A INICIAR SESIÓN
                    NavigationLink {
                        LoginView()
                    } label: {

                        Text("¿Ya tienes una cuenta?")
                            .font(.system(size: 15))
                            .foregroundStyle(.white)
                        +
                        Text(" Iniciar sesión")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                            .underline()
                    }
                    .padding(.top, 18)

                    Spacer()
                }
                .frame(width: geometry.size.width)
            }
        }
        .ignoresSafeArea(.all)
        .navigationBarBackButtonHidden(false)
        .alert(tituloAlerta, isPresented: $mostrarAlerta) {
            Button("Aceptar", role: .cancel) { }
        } message: {
            Text(mensajeAlerta)
        }
    }

    // MARK: - REGISTRAR USUARIO

    @MainActor
    private func registrarUsuario() async {

        let email = correo.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard email.contains("@"), email.contains(".") else {

            tituloAlerta = "Correo inválido"
            mensajeAlerta = "Introduce un correo electrónico válido."
            mostrarAlerta = true
            return
        }

        guard contrasena.count >= 6 else {

            tituloAlerta = "Contraseña inválida"
            mensajeAlerta = "La contraseña debe tener al menos 6 caracteres."
            mostrarAlerta = true
            return
        }

        cargando = true

        defer {
            cargando = false
        }

        do {

            let respuesta = try await APIService.shared.register(
                email: email,
                password: contrasena
            )

            tituloAlerta = "¡Registro exitoso!"

            mensajeAlerta = """
            Tu cuenta fue creada correctamente.

            Correo: \(respuesta.email)

            Ahora puedes iniciar sesión.
            """

            mostrarAlerta = true

        } catch {

            tituloAlerta = "Error al registrarse"
            mensajeAlerta = error.localizedDescription
            mostrarAlerta = true
        }
    }
}

#Preview {
    NavigationStack {
        RegisterView()
    }
}
