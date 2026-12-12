//
//  User.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//

import Foundation

struct User: Identifiable {
    let id = UUID()
    let name: String
    let imageName: String
    let points: Int
}
