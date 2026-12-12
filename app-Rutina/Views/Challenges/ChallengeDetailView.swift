//
//  ChallengeDetailView.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//
import SwiftUI
import SwiftData

struct ChallengeDetailView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(AppState.self) private var appState
    @Bindable var challenge: Challenge

    @State private var enviando = false
    @State private var mostrarError = false
    @State private var mensajeError = ""

    // MARK: - Guardar progreso en la API

    
    private func guardarProgresoEnAPI(completado: Bool) async {

        let userID = UserDefaults.standard.string(forKey: "userId") ?? ""

        let payload: [String: Any] = [
            "tipo": "progreso_reto",
            "userId": userID,
            "retoId": challenge.retoID,
            "titulo": challenge.title,
            "completado": completado,
            "puntosGanados": completado ? challenge.points : 0
        ]

        print("ENVIANDO PROGRESO A LA API:")
        print(payload)

        do {
            try await APIService.shared.guardarDatos(payload: payload)
            print("Progreso enviado correctamente a la API.")
        } catch {
            print("Error al enviar progreso: \(error.localizedDescription)")

            mensajeError = """
            El progreso se guardó en el dispositivo, pero no se pudo enviar a la API.

            \(error.localizedDescription)
            """

            mostrarError = true
        }
    }


    // MARK: - Cambiar estado del reto

    private func cambiarEstadoReto() {

        print("INICIANDO CAMBIO DE ESTADO")

        guard !enviando else {
            print("YA SE ESTÁ ENVIANDO")
            return
        }

        let estabaCompletado = challenge.completed
        let nuevoEstado = !estabaCompletado

        print("RETO:", challenge.title)
        print("ID:", challenge.retoID)
        print("ESTADO ANTERIOR:", estabaCompletado)
        print("NUEVO ESTADO:", nuevoEstado)

        challenge.completed = nuevoEstado

        do {
            try modelContext.save()

            if nuevoEstado {
                appState.addAuraPoints(challenge.points)
                print("PUNTOS GANADOS:", challenge.points)
                print("TOTAL AURA:", appState.auraPoints)
            } else {
                appState.removeAuraPoints(challenge.points)
            }

            enviando = true

            Task {
                await guardarProgresoEnAPI(completado: nuevoEstado)
                enviando = false
            }

        } catch {

            challenge.completed = estabaCompletado

            mensajeError = "No se pudo guardar el cambio: \(error.localizedDescription)"
            mostrarError = true

            print("ERROR AL GUARDAR EL RETO:", error)
        }
    }

    // MARK: - Vista principal

    var body: some View {

        ZStack {

            Color.appPurple
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {

                VStack(alignment: .leading, spacing: 24) {

                    // MARK: - CABECERA

                    HStack {

                        Image(systemName: "flame.fill")
                            .font(.system(size: 30))
                            .foregroundStyle(.black)

                        Spacer()

                        Text(challenge.category)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.black)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color.white)
                            .clipShape(Capsule())
                    }

                    // MARK: - NOMBRE DEL RETO

                    Text(challenge.title)
                        .font(.system(size: 30, weight: .bold))
                        .foregroundStyle(.white)

                    // MARK: - DESCRIPCIÓN

                    Text(challenge.challengeDescription)
                        .font(.system(size: 17))
                        .foregroundStyle(.white)
                        .lineSpacing(5)

                    // MARK: - PUNTOS

                    HStack(spacing: 12) {

                        Image(systemName: "star.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(.yellow)

                        VStack(alignment: .leading, spacing: 4) {

                            Text("\(challenge.points) puntos Aura")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundStyle(.white)

                            Text("Recompensa por este reto")
                                .font(.system(size: 14))
                                .foregroundStyle(.white.opacity(0.8))
                        }

                        Spacer()
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                    // MARK: - ESTADO DEL RETO

                    ChallengeCompletionView(
                        completed: $challenge.completed
                    )

                    // MARK: - COMPLETAR RETO

                    Button {

                        print("SE PULSÓ EL BOTÓN COMPLETAR RETO")
                        print("RETO:", challenge.title)
                        print("ID:", challenge.retoID)

                        cambiarEstadoReto()

                    } label: {

                        HStack(spacing: 10) {

                            if enviando {

                                ProgressView()
                                    .tint(.white)

                            } else {

                                Image(systemName: challenge.completed
                                    ? "arrow.uturn.backward"
                                    : "checkmark")
                            }

                            Text(
                                enviando
                                ? "Enviando..."
                                : challenge.completed
                                ? "Marcar como pendiente"
                                : "Completar reto"
                            )
                        }
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 17)
                        .background(Color.black)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .buttonStyle(.plain)
                    .disabled(enviando)

                    // MARK: - MENSAJE INFORMATIVO

                    Text("Tu progreso se guarda en este dispositivo y se envía a la API.")
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.8))
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                }
                .padding(20)
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .navigationTitle("Detalle del reto")

        // MARK: - ALERTA DE ERROR

        .alert("Aviso", isPresented: $mostrarError) {

            Button("Aceptar", role: .cancel) { }

        } message: {

            Text(mensajeError)
        }
    }
}

// MARK: - Preview

#Preview {

    let container = try! ModelContainer(
        for: Challenge.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )

    let reto = Challenge(
        title: "Salir a correr",
        description: "Corre y supera tus propios límites.",
        points: 43,
        category: "Fitness"
    )

    container.mainContext.insert(reto)

    return NavigationStack {

        ChallengeDetailView(challenge: reto)
            .environment(AppState())
    }
    .modelContainer(container)
}

