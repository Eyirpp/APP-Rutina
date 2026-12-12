//
//  CommunityView.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//


import SwiftUI
import SwiftData

struct CommunityView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(AppState.self) private var appState
    @Query private var publicaciones: [Post]

    @AppStorage("nombreUsuario")
    private var nombreUsuario = "Mi usuario"

    @AppStorage("userId")
    private var userID = ""

    @State private var mostrarCrearPublicacion = false
    @State private var cargando = false

    private let baseURL = "https://evolucionistadev.com/api"

    var body: some View {
        ZStack {
            Color.appPurple.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {

                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Quick Burn")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.8))

                            Text("Inicio")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundStyle(.black)
                        }

                        Spacer()

                        NavigationLink {
                            NotificationsView()
                        } label: {
                            Image(systemName: "bell.fill")
                                .font(.system(size: 23))
                                .foregroundStyle(.black)
                                .frame(width: 42, height: 42)
                        }

                        Button {
                            mostrarCrearPublicacion = true
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 29))
                                .foregroundStyle(.black)
                        }
                    }
                    .padding(.top, 20)

                    VStack(alignment: .leading, spacing: 5) {
                        Text("¡Hola, \(nombreUsuario)! 👋")
                            .font(.system(size: 21, weight: .bold))
                            .foregroundStyle(.black)

                        Text("Descubre lo que está haciendo la comunidad.")
                            .font(.system(size: 15))
                            .foregroundStyle(.white)
                    }

                    SectionTitle(title: "Publicaciones recientes")

                    if cargando {
                        ProgressView("Cargando publicaciones...")
                            .tint(.white)
                    }

                    VStack(spacing: 18) {
                        ForEach(publicaciones) { publicacion in
                            PostCard(post: publicacion)
                        }
                    }

                    Spacer().frame(height: 20)
                }
                .padding(.horizontal, 16)
            }
        }
        .task {
            cargarPublicacionesIniciales()
            await obtenerPublicaciones()
        }
        .sheet(isPresented: $mostrarCrearPublicacion) {
            CreatePostView { texto, foto in
                Task {
                    await crearPublicacion(texto: texto, foto: foto)
                }
            }
        }
    }

    // READ: obtener publicaciones desde el servidor
    private func obtenerPublicaciones() async {
        guard let url = URL(string: "\(baseURL)/data") else { return }

        guard let token = UserDefaults.standard.string(forKey: "authToken") else {
            print("No se encontró el token")
            return
        }

        cargando = true
        defer { cargando = false }

        do {
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let http = response as? HTTPURLResponse,
                  (200...299).contains(http.statusCode) else {
                print("Error al obtener publicaciones")
                return
            }

            let registros = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] ?? []

            for registro in registros {
                guard
                    let id = registro["id"] as? String,
                    let payload = registro["payload"] as? [String: Any],
                    let tipo = payload["tipo"] as? String,
                    tipo == "publicacion",
                    let texto = payload["postDescription"] as? String
                else {
                    continue
                }

                let existe = publicaciones.contains {
                    $0.apiRecordID == id
                }

                if !existe {
                    let autor = payload["userName"] as? String ?? "Usuario"
                    let nueva = Post(
                        userName: autor,
                        imageName: "person.circle.fill",
                        postDescription: texto,
                        likes: payload["likes"] as? Int ?? 0,
                        comments: payload["comments"] as? Int ?? 0,
                        apiRecordID: id
                    )

                    modelContext.insert(nueva)
                }
            }

            try modelContext.save()
            print("Publicaciones cargadas desde el API")

        } catch {
            print("Error al consultar publicaciones: \(error)")
        }
    }

    // CREATE: crear una publicación en el servidor
    private func crearPublicacion(texto: String, foto: Data?) async {
        guard let url = URL(string: "\(baseURL)/data") else { return }

        guard let token = UserDefaults.standard.string(forKey: "authToken") else {
            print("No se encontró el token")
            return
        }

        let payload: [String: Any] = [
            "tipo": "publicacion",
            "userName": nombreUsuario,
            "authorID": userID,
            "postDescription": texto,
            "likes": 0,
            "comments": 0
        ]

        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let http = response as? HTTPURLResponse,
                  (200...299).contains(http.statusCode) else {
                print("Error al crear publicación")
                return
            }

            let respuesta = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            let apiID = respuesta?["id"] as? String

            let nueva = Post(
                userName: nombreUsuario,
                imageName: "person.circle.fill",
                postDescription: texto,
                likes: 0,
                comments: 0,
                imageData: foto,
                authorID: userID,
                apiRecordID: apiID
            )

            modelContext.insert(nueva)
            try modelContext.save()
            appState.addPost()

            print("Publicación creada correctamente")

            await obtenerPublicaciones()

        } catch {
            print("Error al crear publicación: \(error)")
        }
    }

    private func cargarPublicacionesIniciales() {
        guard publicaciones.isEmpty else { return }

        let ejemplos = [
            Post(
                userName: "Sofía",
                imageName: "post1",
                postDescription: "Hoy completé mi reto de fitness. 🔥",
                likes: 24,
                comments: 5
            ),
            Post(
                userName: "Carlos",
                imageName: "post2",
                postDescription: "Excelente día para salir y disfrutar una nueva aventura.",
                likes: 31,
                comments: 8
            ),
            Post(
                userName: "Valeria",
                imageName: "post3",
                postDescription: "Nuevo reto completado con mis amigos. 💪",
                likes: 18,
                comments: 3
            )
        ]

        for publicacion in ejemplos {
            modelContext.insert(publicacion)
        }

        do {
            try modelContext.save()
        } catch {
            print("Error al guardar ejemplos: \(error)")
        }
    }
}
