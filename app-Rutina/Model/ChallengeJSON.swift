//
//  ChallengeJSON.swift
//  app-Rutina
//
//  Created by Alumno on 7/11/26.
//


import Foundation

struct ChallengeJSON: Codable, Identifiable {
    let id: Int
    let titulo: String
    let descripcion: String
    let categoria: String
    let puntos: Int
}
