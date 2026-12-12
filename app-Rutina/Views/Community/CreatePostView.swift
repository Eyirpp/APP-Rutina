//
//  CreatePostView.swift
//  app-Rutina
//
//  Created by Alumno on 31/10/26.
//




import SwiftUI
import PhotosUI

struct CreatePostView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var descripcion = ""
    @State private var fotoSeleccionada: PhotosPickerItem?
    @State private var datosFoto: Data?

    let onPublish: (String, Data?) -> Void

    var body: some View {

        ZStack {
            Color.appPurple
                .ignoresSafeArea()

            VStack(spacing: 25) {

                HStack {
                    Button("Cancelar") {
                        dismiss()
                    }
                    .foregroundStyle(.white)

                    Spacer()

                    Text("Nueva publicación")
                        .font(.headline)
                        .foregroundStyle(.white)

                    Spacer()

                    Button("Publicar") {
                        let texto = descripcion.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        )

                        guard !texto.isEmpty || datosFoto != nil else { return }

                        onPublish(texto, datosFoto)
                        dismiss()
                    }
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .disabled(
                        descripcion.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty && datosFoto == nil
                    )
                }

                TextField(
                    "¿Qué quieres compartir con la comunidad?",
                    text: $descripcion,
                    axis: .vertical
                )
                .lineLimit(5...10)
                .padding()
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 15))

                PhotosPicker(
                    selection: $fotoSeleccionada,
                    matching: .images
                ) {
                    Label("Seleccionar foto de galería", systemImage: "photo")
                        .font(.headline)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                if let datosFoto,
                   let uiImage = UIImage(data: datosFoto) {

                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 250)
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                    
                    .foregroundStyle(.white)
                }

                Spacer()
            }
            .padding()
        }
        .onChange(of: fotoSeleccionada) { _, nuevaFoto in
            guard let nuevaFoto else { return }

            Task {
                do {
                    let imagen = try await nuevaFoto.loadTransferable(type: Data.self)
                    if let imagen {
                        datosFoto = imagen
                    }
                } catch {
                    print("Error al cargar la foto: \(error)")
                }
            }
        }
    }
}
