//
//  CommentsView.swift
//  app-Rutina
//
//  Created by Alumno on 21/11/26.
//


import SwiftUI
import SwiftData

struct CommentsView: View {
    let post: Post

    @Environment(\.modelContext) private var modelContext
    @AppStorage("nombreUsuario") private var nombreUsuario = "Mi usuario"

    @Query private var todosLosComentarios: [Comment]

    @State private var nuevoComentario = ""
    @State private var comentarioSeleccionado: Comment?

    private var comentarios: [Comment] {
        todosLosComentarios
            .filter {
                $0.postID == post.id &&
                $0.parentCommentID == nil
            }
            .sorted {
                $0.createdAt < $1.createdAt
            }
    }

    var body: some View {
        VStack(spacing: 0) {

            Text("Comentarios")
                .font(.system(size: 24, weight: .bold))
                .padding()

            Divider()

            if comentarios.isEmpty {
                Spacer()

                Text("Todavía no hay comentarios")
                    .foregroundStyle(.gray)

                Spacer()
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 15) {
                        ForEach(comentarios) { comentario in
                            VStack(alignment: .leading, spacing: 8) {

                                VStack(alignment: .leading, spacing: 5) {
                                    Text(comentario.userName)
                                        .font(.system(size: 14, weight: .bold))

                                    Text(comentario.text)
                                        .font(.system(size: 14))
                                }

                                Button {
                                    comentarioSeleccionado = comentario
                                } label: {
                                    Text("Responder")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(.purple)
                                }

                                // Respuestas
                                let respuestas = todosLosComentarios
                                    .filter {
                                        $0.postID == post.id &&
                                        $0.parentCommentID == comentario.id
                                    }
                                    .sorted {
                                        $0.createdAt < $1.createdAt
                                    }

                                ForEach(respuestas) { respuesta in
                                    HStack(alignment: .top, spacing: 8) {
                                        Rectangle()
                                            .fill(Color.purple.opacity(0.4))
                                            .frame(width: 3)

                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(respuesta.userName)
                                                .font(.system(size: 13, weight: .bold))

                                            Text(respuesta.text)
                                                .font(.system(size: 13))
                                        }
                                    }
                                    .padding(.leading, 15)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(Color.gray.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding()
                }
            }

            Divider()

            if let comentarioSeleccionado {
                HStack {
                    Text("Respondiendo a \(comentarioSeleccionado.userName)")
                        .font(.system(size: 13))
                        .foregroundStyle(.purple)

                    Spacer()

                    Button {
                        self.comentarioSeleccionado = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.gray)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 10)
            }

            HStack {
                TextField(
                    comentarioSeleccionado == nil
                    ? "Escribe un comentario..."
                    : "Escribe tu respuesta...",
                    text: $nuevoComentario
                )
                .textFieldStyle(.roundedBorder)

                Button {
                    agregarComentario()
                } label: {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(.purple)
                }
                .disabled(
                    nuevoComentario.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    ).isEmpty
                )
            }
            .padding()
        }
    }

    private func agregarComentario() {
        let texto = nuevoComentario.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !texto.isEmpty else { return }

        let comentario = Comment(
            postID: post.id,
            userName: nombreUsuario,
            text: texto,
            parentCommentID: comentarioSeleccionado?.id
        )

        modelContext.insert(comentario)

        do {
            try modelContext.save()

            if comentarioSeleccionado == nil {
                post.comments += 1
            }

            nuevoComentario = ""
            comentarioSeleccionado = nil

        } catch {
            print("Error al guardar comentario: \(error)")
        }
    }
}
