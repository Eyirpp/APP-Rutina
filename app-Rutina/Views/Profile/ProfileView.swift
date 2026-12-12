//
//  ProfileView.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//


import SwiftUI
import SwiftData
import PhotosUI
import UIKit

struct ProfileView: View {

    @Environment(AppState.self) private var appState

    @Query(sort: \Challenge.title)
    private var retos: [Challenge]

    @AppStorage("nombreUsuario")
    private var nombre = "Mi usuario"

    @AppStorage("correoUsuario")
    private var correo = "usuario@email.com"

    @AppStorage("fotoPerfil")
    private var fotoPerfil = ""

    @State private var fotoSeleccionada: PhotosPickerItem?

    private var totalRetosCompletados: Int {
        retos.filter { $0.completed }.count
    }

    var body: some View {

        ZStack {
            Color.appPurple
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {

                VStack(alignment: .leading, spacing: 24) {

                    // ENCABEZADO
                    HStack {
                        Text("Mi perfil")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(.black)

                        Spacer()

                        NavigationLink {
                            SettingsView()
                        } label: {
                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 27))
                                .foregroundStyle(.black)
                        }

                        NavigationLink {
                            EditProfileView(
                                nombre: $nombre,
                                correo: $correo
                            )
                        } label: {
                            Image(systemName: "pencil.circle.fill")
                                .font(.system(size: 30))
                                .foregroundStyle(.black)
                        }
                    }
                    .padding(.top, 15)

                   
                    // INFORMACIÓN DEL USUARIO
                    HStack(spacing: 16) {

                        PhotosPicker(
                            selection: $fotoSeleccionada,
                            matching: .images,
                            photoLibrary: .shared()
                        ) {
                            Group {
                                if let datos = Data(base64Encoded: fotoPerfil),
                                   let imagen = UIImage(data: datos) {

                                    Image(uiImage: imagen)
                                        .resizable()
                                        .scaledToFill()

                                } else {

                                    Image(systemName: "person.crop.circle.fill")
                                        .resizable()
                                        .scaledToFit()
                                        .foregroundStyle(.purple)
                                }
                            }
                            .frame(width: 85, height: 85)
                            .clipShape(Circle())
                        }
                        .buttonStyle(.plain)

                        VStack(alignment: .leading, spacing: 7) {

                            Text(nombre)
                                .font(.system(size: 22, weight: .bold))
                                .foregroundStyle(Color(red: 0.25, green: 0.10, blue: 0.40))
                                .lineLimit(2)

                            Text(correo)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(Color.gray.opacity(0.9))
                                .lineLimit(2)

                            HStack(spacing: 5) {
                                Image(systemName: "flame.fill")
                                    .foregroundStyle(.purple)

                                Text("Miembro de Quick Burn")
                                    .foregroundStyle(.purple)
                            }
                            .font(.system(size: 12, weight: .bold))
                        }

                        Spacer(minLength: 0)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .shadow(color: .black.opacity(0.10), radius: 5, y: 3)

                    // TARJETA AURA
                    VStack(alignment: .leading, spacing: 12) {

                        HStack {
                            Image(systemName: "flame.fill")
                                .font(.system(size: 23))
                                .foregroundStyle(.purple)

                            Text("Mis puntos Aura")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(.black)

                            Spacer()

                            Image(systemName: "sparkles")
                                .font(.system(size: 22))
                                .foregroundStyle(.purple)
                        }

                        HStack(alignment: .firstTextBaseline, spacing: 8) {

                            Text("\(appState.auraPoints)")
                                .font(.system(size: 38, weight: .bold))
                                .foregroundStyle(.purple)

                            Text("AURA")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.black.opacity(0.6))
                        }

                        Text("Sigue completando retos para conseguir más puntos.")
                            .font(.system(size: 13))
                            .foregroundStyle(.black.opacity(0.65))
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 20))

                    // ESTADÍSTICAS
                    VStack(alignment: .leading, spacing: 14) {

                        Text("Mi progreso")
                            .font(.system(size: 21, weight: .bold))
                            .foregroundStyle(.black)

                        HStack(spacing: 10) {

                            ProfileStat(
                                title: "Retos",
                                value: "\(totalRetosCompletados)",
                                icon: "checkmark.circle.fill"
                            )

                            ProfileStat(
                                title: "Posts",
                                value: "\(appState.userPosts)",
                                icon: "photo.fill"
                            )

                            ProfileStat(
                                title: "Aura",
                                value: "\(appState.auraPoints)",
                                icon: "star.fill"
                            )
                        }
                    }

                    // ACTIVIDAD
                    VStack(alignment: .leading, spacing: 16) {

                        Text("Mi actividad")
                            .font(.system(size: 21, weight: .bold))
                            .foregroundStyle(.black)

                        HStack(spacing: 12) {

                            Image(systemName: "trophy.fill")
                                .font(.system(size: 23))
                                .foregroundStyle(.purple)

                            VStack(alignment: .leading, spacing: 4) {

                                Text("Completa nuevos retos")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(.black)

                                Text("Supera tus objetivos y gana Aura.")
                                    .font(.system(size: 12))
                                    .foregroundStyle(.gray)
                            }

                            Spacer()
                        }

                        Divider()

                        HStack(spacing: 12) {

                            Image(systemName: "person.2.fill")
                                .font(.system(size: 23))
                                .foregroundStyle(.purple)

                            VStack(alignment: .leading, spacing: 4) {

                                Text("Comparte con la comunidad")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(.black)

                                Text("Publica tus experiencias y logros.")
                                    .font(.system(size: 12))
                                    .foregroundStyle(.gray)
                            }

                            Spacer()
                        }
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 20))

                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 20)
            }
        }
        .onChange(of: fotoSeleccionada) { _, nuevaFoto in

            guard let nuevaFoto else { return }

            Task {
                do {
                    if let datos = try await nuevaFoto.loadTransferable(type: Data.self) {
                        fotoPerfil = datos.base64EncodedString()
                    }
                } catch {
                    print("Error al cargar la fotografía: \(error)")
                }
            }
        }
    }
}

// TARJETAS DE ESTADÍSTICAS
struct ProfileStat: View {

    let title: String
    let value: String
    let icon: String

    var body: some View {

        VStack(spacing: 10) {

            Image(systemName: icon)
                .font(.system(size: 23))
                .foregroundStyle(.purple)

            Text(value)
                .font(.system(size: 21, weight: .bold))
                .foregroundStyle(.black)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.gray)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 105)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    let container = try! ModelContainer(
        for: Challenge.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )

    return NavigationStack {
        ProfileView()
            .environment(AppState())
    }
    .modelContainer(container)
}
