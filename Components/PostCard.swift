//
//  PostCard.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//


import SwiftUI
import SwiftData
import UIKit

struct PostCard: View {

    @Bindable var post: Post

    @Environment(\.modelContext) private var modelContext

    @State private var mostrarComentarios = false
    @State private var mostrarEliminar = false
    @State private var mostrarEditar = false
    @State private var textoEditado = ""
    
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            // Autor y opciones
            HStack {
                UserAvatar(imageName: post.imageName)

                Text(post.userName)
                    .font(.system(size: 15, weight: .semibold))

                Spacer()

                Menu {
                    Button {
                        textoEditado = post.postDescription
                        mostrarEditar = true
                    } label: {
                        Label("Editar publicación", systemImage: "pencil")
                    }

                    Button(role: .destructive) {
                        mostrarEliminar = true
                    } label: {
                        Label("Eliminar publicación", systemImage: "trash")
                    }

                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 22))
                        .foregroundStyle(.black)
                        .padding(8)
                }//
            }

            // Foto
            if let datos = post.imageData,
               let imagen = UIImage(data: datos) {

                Image(uiImage: imagen)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 220)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 12))

            } else if post.imageName == "person.circle.fill" {

                ZStack {
                    Color.gray.opacity(0.15)

                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(.gray)
                        .frame(width: 100, height: 100)
                }
                .frame(height: 220)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            } else {

                Image(post.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 220)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            // Descripción
            Text(post.postDescription)
                .font(.system(size: 14))

            // Likes y comentarios
            HStack {

                Button {
                    if post.isLiked {
                        post.likes = max(0, post.likes - 1)
                        post.isLiked = false
                    } else {
                        post.likes += 1
                        post.isLiked = true
                    }
                } label: {
                    Label(
                        "\(post.likes)",
                        systemImage: post.isLiked ? "heart.fill" : "heart"
                    )
                    .foregroundStyle(post.isLiked ? .red : .black)
                }
                .buttonStyle(.plain)

                Button {
                    mostrarComentarios = true
                } label: {
                    Label(
                        "\(post.comments)",
                        systemImage: "message"
                    )
                    .foregroundStyle(.black)
                }
                .buttonStyle(.plain)

                Spacer()
            }
        }
        .padding()
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14))

        .sheet(isPresented: $mostrarComentarios) {
            CommentsView(post: post)
        }

        // Ventana para editar
        .alert("Editar publicacion", isPresented: $mostrarEditar){
            TextField("Descripcion", text: $textoEditado)
            Button("Guardar") {
                Task {
                    await actualizarPublicacion()
                }
            }
            Button("Cancelar" , role: .cancel) { }
        }message: {
            Text("Modifica el texto de tu publicación.")
        }

        // Confirmación para eliminar
        .alert("Eliminar publicación", isPresented: $mostrarEliminar) {
            Button("Eliminar", role: .destructive) {
                Task {
                    await eliminarPublicacion()
                }
            }

            Button("Cancelar", role: .cancel) { }

        } message: {
            Text("¿Seguro que deseas eliminar esta publicación?")
        }
    }

    // UPDATE: actualizar publicación en el API
    private func actualizarPublicacion() async {

        guard let id = post.apiRecordID else {
            print("Esta publicación no tiene ID del servidor")
            return
        }

        guard !textoEditado.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }

        let payload: [String: Any] = [
            "tipo": "publicacion",
            "userName": post.userName,
            "authorID": post.authorID ?? "",
            "postDescription": textoEditado,
            "likes": post.likes,
            "comments": post.comments
        ]

        do {
            try await APIService.shared.actualizarDatos(
                apiRecordID: id,
                payload: payload
            )

            post.postDescription = textoEditado
            try modelContext.save()

            print("Publicación actualizada correctamente")

        } catch {
            print("Error al actualizar publicación: \(error)")
        }
    }

    // DELETE: eliminar publicación del API
    private func eliminarPublicacion() async {

        guard let id = post.apiRecordID else {
            print("Esta publicación no tiene ID del servidor")
            return
        }

        do {
            try await APIService.shared.eliminarDatos(
                apiRecordID: id
            )

            modelContext.delete(post)
            try modelContext.save()

            print("Publicación eliminada correctamente")

        } catch {
            print("Error al eliminar publicación: \(error)")
        }
    }
}
