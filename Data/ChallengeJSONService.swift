//
//  ChallengeJSONService.swift
//  app-Rutina
//
//  Created by Alumno on 7/11/26.
//


import Foundation

struct ChallengeJSONService {

    static func cargarRetos() -> [ChallengeJSON] {
        guard let url = Bundle.main.url(
            forResource: "retos",
            withExtension: "json"
        ) else {
            print("No se encontró retos.json")
            return []
        }

        do {
            let datos = try Data(contentsOf: url)
            let retos = try JSONDecoder().decode(
                [ChallengeJSON].self,
                from: datos
            )

            print("Retos cargados:", retos.count)
            return retos

        } catch {
            print("Error al leer JSON:", error)
            return []
        }
    }
}
