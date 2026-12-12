//
//  NotificationsView.swift
//  app-Rutina
//
//  Created by Alumno on 31/10/26.
//

import SwiftUI

struct NotificationsView: View {

    // MARK: - MODELO

    struct Notificacion: Identifiable, Codable, Equatable {
        var id: UUID = UUID()
        var titulo: String
        var mensaje: String
        var icono: String
        var fecha: String
        var leida: Bool = false
    }

    // MARK: - ESTADO

    @State private var notificaciones: [Notificacion] = [

        Notificacion(
            titulo: "¡Reto completado!",
            mensaje: "Has completado un reto y ganado 50 puntos Aura.",
            icono: "flame.fill",
            fecha: "Hoy"
        ),

        Notificacion(
            titulo: "Nuevo seguidor",
            mensaje: "Un usuario comenzó a seguir tu actividad.",
            icono: "person.fill",
            fecha: "Ayer"
        ),

        Notificacion(
            titulo: "Comunidad",
            mensaje: "Tu publicación recibió nuevos Me gusta.",
            icono: "heart.fill",
            fecha: "Ayer"
        ),

        Notificacion(
            titulo: "¡Sigue avanzando!",
            mensaje: "Completa nuevos retos y consigue más puntos Aura.",
            icono: "trophy.fill",
            fecha: "Hoy"
        )
    ]

    private let claveGuardado = "notificacionesQuickBurn"

    private var noLeidas: Int {
        notificaciones.filter { !$0.leida }.count
    }

    // MARK: - VISTA PRINCIPAL

    var body: some View {

        ZStack {

            Color.appPurple
                .ignoresSafeArea()

            VStack(spacing: 20) {

                // ENCABEZADO
                HStack {

                    VStack(alignment: .leading, spacing: 5) {

                        Text("Quick Burn")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.75))

                        Text("Notificaciones")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(.white)
                    }

                    Spacer()

                    ZStack(alignment: .topTrailing) {

                        Image(systemName: "bell.fill")
                            .font(.system(size: 23))
                            .foregroundStyle(.white)
                            .padding(14)
                            .background(.white.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 15))

                        if noLeidas > 0 {

                            Text("\(noLeidas)")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 20, height: 20)
                                .background(.red)
                                .clipShape(Circle())
                                .offset(x: 5, y: -5)
                        }
                    }
                }
                .padding(.top, 20)

                // RESUMEN
                HStack {

                    VStack(alignment: .leading, spacing: 5) {

                        Text("Tu actividad")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(.black)

                        Text(
                            noLeidas == 0
                            ? "Estás al día con tus notificaciones."
                            : "Tienes \(noLeidas) notificaciones sin leer."
                        )
                        .font(.system(size: 13))
                        .foregroundStyle(.gray)
                    }

                    Spacer()

                    Image(systemName: "sparkles")
                        .font(.system(size: 27))
                        .foregroundStyle(Color.appPurple)
                }
                .padding(16)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 18))

                // BOTÓN MARCAR TODAS
                HStack {

                    Text("Recientes")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)

                    Spacer()

                    Button("Leer todas") {
                        marcarTodasLeidas()
                    }
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                    .disabled(noLeidas == 0)
                    .opacity(noLeidas == 0 ? 0.5 : 1)
                }

                // LISTA
                ScrollView(showsIndicators: false) {

                    VStack(spacing: 12) {

                        if notificaciones.isEmpty {

                            Text("No tienes notificaciones todavía.")
                                .foregroundStyle(.white)
                                .padding(30)

                        } else {

                            ForEach(notificaciones.indices, id: \.self) { indice in

                                tarjetaNotificacion(indice: indice)
                            }
                        }
                    }
                    .padding(.bottom, 20)
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 18)
        }
        .onAppear {
            cargarNotificaciones()
        }
        .onChange(of: notificaciones) { nuevasNotificaciones in
            guardarNotificaciones(nuevasNotificaciones)
        }
    }

    // MARK: - TARJETA

    private func tarjetaNotificacion(indice: Int) -> some View {

        let notificacion = notificaciones[indice]

        return Button {

            notificaciones[indice].leida = true

        } label: {

            HStack(alignment: .top, spacing: 13) {

                Image(systemName: notificacion.icono)
                    .font(.system(size: 21))
                    .foregroundStyle(Color.appPurple)
                    .frame(width: 48, height: 48)
                    .background(Color.appPurple.opacity(0.12))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 6) {

                    HStack {

                        Text(notificacion.titulo)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.black)

                        Spacer()

                        if !notificacion.leida {

                            Circle()
                                .fill(Color.appPurple)
                                .frame(width: 9, height: 9)
                        }
                    }

                    Text(notificacion.mensaje)
                        .font(.system(size: 13))
                        .foregroundStyle(.gray)
                        .multilineTextAlignment(.leading)

                    Text(notificacion.fecha)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color.appPurple)
                }

                Spacer(minLength: 0)
            }
            .padding(15)
            .background(
                notificacion.leida
                ? Color.white.opacity(0.85)
                : Color.white
            )
            .clipShape(RoundedRectangle(cornerRadius: 17))
            .overlay {
                RoundedRectangle(cornerRadius: 17)
                    .stroke(
                        notificacion.leida
                        ? Color.clear
                        : Color.appPurple.opacity(0.35),
                        lineWidth: 1.5
                    )
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - MARCAR COMO LEÍDAS

    private func marcarTodasLeidas() {

        for indice in notificaciones.indices {
            notificaciones[indice].leida = true
        }
    }

    // MARK: - GUARDAR

    private func guardarNotificaciones(
        _ nuevas: [Notificacion]
    ) {

        do {

            let datos = try JSONEncoder().encode(nuevas)

            UserDefaults.standard.set(
                datos,
                forKey: claveGuardado
            )

        } catch {

            print("Error al guardar notificaciones:", error)
        }
    }

    // MARK: - CARGAR

    private func cargarNotificaciones() {

        guard let datos = UserDefaults.standard.data(
            forKey: claveGuardado
        ) else {
            return
        }

        do {

            notificaciones = try JSONDecoder().decode(
                [Notificacion].self,
                from: datos
            )

        } catch {

            print("Error al cargar notificaciones:", error)
        }
    }
}

#Preview {
    NotificationsView()
}
