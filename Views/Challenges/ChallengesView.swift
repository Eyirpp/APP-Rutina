
import SwiftUI
import SwiftData

struct ChallengesView: View {

    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Challenge.title)
    private var retos: [Challenge]

    @State private var categoriaSeleccionada = "Todos"

    private let categorias = [
        "Todos",
        "Fitness",
        "Social",
        "Aventura"
    ]

    // MARK: - Retos filtrados

    private var retosFiltrados: [Challenge] {
        if categoriaSeleccionada == "Todos" {
            return retos
        }

        return retos.filter {
            $0.category == categoriaSeleccionada
        }
    }

    // MARK: - Cargar retos desde JSON

    private func cargarRetosDesdeJSON() {

        guard retos.isEmpty else {
            print("Ya existen \(retos.count) retos guardados.")
            return
        }

        let retosJSON = ChallengeJSONService.cargarRetos()

        guard !retosJSON.isEmpty else {
            print("No se pudieron cargar los retos desde JSON.")
            return
        }

        for retoJSON in retosJSON {

            let nuevoReto = Challenge(
                retoID: retoJSON.id,
                title: retoJSON.titulo,
                description: retoJSON.descripcion,
                points: retoJSON.puntos,
                category: retoJSON.categoria
            )

            modelContext.insert(nuevoReto)
        }

        do {
            try modelContext.save()
            print("Retos cargados correctamente desde retos.json.")
        } catch {
            print("Error al guardar los retos: \(error)")
        }
    }

    // MARK: - Cargar retos desde la API

    @MainActor
    private func cargarRetosDesdeAPI() async {

        do {

            let retosAPI = try await APIService.shared.obtenerRetos()

            print("Retos recibidos desde API: \(retosAPI.count)")

            // Consultar los retos que ya están guardados
            let descriptor = FetchDescriptor<Challenge>()
            let retosGuardados = try modelContext.fetch(descriptor)

            // Obtener los identificadores existentes
            let idsExistentes = Set(
                retosGuardados.map { $0.retoID }
            )

            // Insertar solamente los retos nuevos
            for retoAPI in retosAPI {

                if !idsExistentes.contains(retoAPI.retoID) {

                    let nuevoReto = Challenge(
                        retoID: retoAPI.retoID,
                        title: retoAPI.titulo,
                        description: retoAPI.descripcion,
                        points: retoAPI.puntos,
                        category: retoAPI.categoria,
                        apiRecordID: retoAPI.apiRecordID
                    )

                    modelContext.insert(nuevoReto)

                    print("Nuevo reto agregado: \(retoAPI.titulo)")
                }
            }

            try modelContext.save()

            print("Retos de la API guardados correctamente.")

        } catch {

            print(
                "ERROR AL CARGAR RETOS DE API:",
                error.localizedDescription
            )
        }
    }

    // MARK: - Vista principal

    var body: some View {

        ZStack {

            Color.appPurple
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {

                VStack(alignment: .leading, spacing: 20) {

                    // MARK: - Encabezado

                    HStack {

                        Text("Retos")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(.black)

                        Spacer()

                        Image(systemName: "flame.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(.black)
                    }
                    .padding(.top, 20)

                    // MARK: - Descripción

                    Text("Elige un reto y gana Aura")
                        .font(.system(size: 16))
                        .foregroundStyle(.white)

                    // MARK: - Categorías

                    ScrollView(
                        .horizontal,
                        showsIndicators: false
                    ) {

                        HStack(spacing: 10) {

                            ForEach(categorias, id: \.self) { categoria in

                                Button {

                                    categoriaSeleccionada = categoria

                                } label: {

                                    Text(categoria)
                                        .font(
                                            .system(
                                                size: 14,
                                                weight: .semibold
                                            )
                                        )
                                        .foregroundStyle(
                                            categoriaSeleccionada == categoria
                                            ? .white
                                            : .black
                                        )
                                        .padding(.horizontal, 18)
                                        .frame(height: 40)
                                        .background(
                                            categoriaSeleccionada == categoria
                                            ? Color.black
                                            : Color.white
                                        )
                                        .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // MARK: - Título

                    SectionTitle(title: "Todos los retos")

                    // MARK: - Lista de retos

                    if retosFiltrados.isEmpty {

                        VStack(spacing: 12) {

                            Image(systemName: "flag.checkered")
                                .font(.system(size: 35))
                                .foregroundStyle(.white)

                            Text(
                                retos.isEmpty
                                ? "Cargando o preparando los retos..."
                                : "No hay retos en esta categoría."
                            )
                            .font(.system(size: 15))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 30)

                    } else {

                        VStack(spacing: 14) {

                            ForEach(retosFiltrados) { reto in

                                NavigationLink {

                                    ChallengeDetailView(
                                        challenge: reto
                                    )

                                } label: {

                                    ChallengeCard(
                                        title: reto.title,
                                        description: reto.challengeDescription,
                                        points: reto.points
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    Spacer()
                        .frame(height: 20)
                }
                .padding(.horizontal, 16)
            }
        }
        .ignoresSafeArea(edges: .bottom)

        // MARK: - Carga inicial

        .task {

            print("Retos encontrados: \(retos.count)")

            // Primero carga los cuatro retos locales
            cargarRetosDesdeJSON()

            // Después consulta los nuevos retos de la API
            await cargarRetosDesdeAPI()
        }
    }
}

// MARK: - Preview

#Preview {

    NavigationStack {

        ChallengesView()
    }
    .modelContainer(for: Challenge.self)
}
