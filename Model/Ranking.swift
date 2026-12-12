//
//  Ranking.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//

import Foundation

struct Ranking: Identifiable {
    let id = UUID()
    let position: Int
    let userName: String
    let points: Int
    let imageName: String
}
