//
//  RankingView.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//


import SwiftUI

struct RankingView: View {

    @State private var usuarios: [Ranking] = []
    @State private var cargando = true
    @State private var mensajeError: String?

    var body: some View {

        ZStack {
            Color.appPurple.ignoresSafeArea()

            ScrollView(showsIndicators: false) {

                VStack(spacing: 24) {

                    // ENCABEZADO
                    HStack {

                        VStack(alignment: .leading, spacing: 5) {
                            Text("Quick Burn")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.75))

                            Text("Ranking")
                                .font(.system(size: 30, weight: .bold))
                                .foregroundStyle(.white)
                        }

                        Spacer()

                        Image(systemName: "trophy.fill")
                            .font(.system(size: 25))
                            .foregroundStyle(.yellow)
                            .padding(14)
                            .background(.white.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(.top, 20)

                    // DESCRIPCIÓN
                    HStack {
                        Text("¡Los usuarios con más Aura!")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.white.opacity(0.9))

                        Spacer()

                        Image(systemName: "flame.fill")
                            .foregroundStyle(.orange)
                    }

                    // CONTENIDO
                    if cargando {

                        ProgressView("Cargando ranking...")
                            .tint(.white)
                            .foregroundStyle(.white)
                            .padding(30)

                    } else if let mensajeError = mensajeError {

                        VStack(spacing: 12) {
                            Image(systemName: "wifi.exclamationmark")
                                .font(.system(size: 35))

                            Text(mensajeError)
                                .multilineTextAlignment(.center)

                            Button("Volver a intentar") {
                                Task {
                                    await cargarRanking()
                                }
                            }
                            .fontWeight(.bold)
                            .padding()
                            .background(.white)
                            .foregroundStyle(Color.appPurple)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .foregroundStyle(.white)
                        .padding()

                    } else if usuarios.isEmpty {

                        VStack(spacing: 12) {
                            Image(systemName: "trophy")
                                .font(.system(size: 45))

                            Text("Todavía no hay participantes")
                                .font(.headline)

                            Text("Completa retos y gana puntos Aura.")
                                .font(.subheadline)
                        }
                        .foregroundStyle(.white)
                        .padding(30)

                    } else {

                        // PODIO
                        if usuarios.count >= 3 {

                            VStack(alignment: .leading, spacing: 18) {

                                Text("TOP 3")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundStyle(.white)

                                HStack(alignment: .bottom, spacing: 10) {

                                    RankingPodiumCard(
                                        usuario: usuarios[1],
                                        puesto: 2
                                    )

                                    RankingPodiumCard(
                                        usuario: usuarios[0],
                                        puesto: 1
                                    )

                                    RankingPodiumCard(
                                        usuario: usuarios[2],
                                        puesto: 3
                                    )
                                }
                            }
                        }

                        // LISTA DE PARTICIPANTES
                        VStack(alignment: .leading, spacing: 14) {

                            Text("CLASIFICACIÓN")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(.white)

                            let restantes = usuarios.count >= 3
                                ? Array(usuarios.dropFirst(3))
                                : usuarios

                            ForEach(restantes) { usuario in
                                RankingListRow(usuario: usuario)
                            }
                        }
                    }

                    // PIE
                    Text("Sigue completando retos para subir de posición 🔥")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 15)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 30)
            }
            .refreshable {
                await cargarRanking()
            }
        }
        .task {
            await cargarRanking()
        }
    }

    // CARGAR DATOS DE LA API
    private func cargarRanking() async {

        cargando = true
        mensajeError = nil

        defer {
            cargando = false
        }

        do {
            let resultado = try await APIService.shared.obtenerRanking()

            usuarios = resultado.sorted {
                $0.points > $1.points
            }

            print("RANKING RECIBIDO:", usuarios.count)

        } catch {

            mensajeError = error.localizedDescription

            print("ERROR AL CARGAR RANKING:", error)
        }
    }
}

// MARK: - TARJETA DEL PODIO

struct RankingPodiumCard: View {

    let usuario: Ranking
    let puesto: Int

    private var colorMedalla: Color {
        switch puesto {
        case 1:
            return .yellow
        case 2:
            return .gray
        default:
            return Color.orange
        }
    }

    var body: some View {

        VStack(spacing: 10) {

            if puesto == 1 {
                Image(systemName: "crown.fill")
                    .font(.system(size: 23))
                    .foregroundStyle(.yellow)
            } else {
                Image(systemName: "medal.fill")
                    .font(.system(size: 23))
                    .foregroundStyle(colorMedalla)
            }

            ZStack {
                Circle()
                    .fill(colorMedalla.opacity(0.18))
                    .frame(width: puesto == 1 ? 66 : 54,
                           height: puesto == 1 ? 66 : 54)

                Text(String(usuario.userName.prefix(1)).uppercased())
                    .font(.system(size: 25, weight: .bold))
                    .foregroundStyle(colorMedalla)
            }

            Text(usuario.userName)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.black)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text("\(usuario.points) Aura")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.appPurple)

            Text("#\(puesto)")
                .font(.system(size: 17, weight: .heavy))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.appPurple)
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 12,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: 12
                    )
                )
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 12)
        .padding(.horizontal, 6)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .stroke(
                    puesto == 1 ? Color.yellow : .clear,
                    lineWidth: 3
                )
        }
        .offset(y: puesto == 1 ? -8 : 0)
    }
}

// MARK: - FILA DE CLASIFICACIÓN

struct RankingListRow: View {

    let usuario: Ranking

    var body: some View {

        HStack(spacing: 13) {

            Text("#\(usuario.position)")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Color.appPurple)
                .frame(width: 38, height: 38)
                .background(Color.appPurple.opacity(0.12))
                .clipShape(Circle())

            ZStack {
                Circle()
                    .fill(Color.appPurple.opacity(0.15))
                    .frame(width: 43, height: 43)

                Text(String(usuario.userName.prefix(1)).uppercased())
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color.appPurple)
            }

            VStack(alignment: .leading, spacing: 4) {

                Text(usuario.userName)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.black)

                Text("Participante")
                    .font(.system(size: 12))
                    .foregroundStyle(.gray)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {

                Text("\(usuario.points)")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.appPurple)

                Text("Aura")
                    .font(.system(size: 11))
                    .foregroundStyle(.gray)
            }

            Image(systemName: "flame.fill")
                .foregroundStyle(.orange)
        }
        .padding(13)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 17))
    }
}

#Preview {
    RankingView()
}
