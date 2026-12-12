//
//  Reto.swift
//  app-Rutina
//
//  Created by Alumno on 10/10/26.
//


import Foundation
import SwiftData

@Model
class Reto {
    var nombre: String
    var puntos: Int
    var completado: Bool

    init(
        nombre: String,
        puntos: Int,
        completado: Bool = false
    ) {
        self.nombre = nombre
        self.puntos = puntos
        self.completado = completado
    }
}
