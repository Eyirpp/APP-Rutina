//
//  Message.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//

import Foundation

struct Message: Identifiable {
    let id = UUID()
    let userName: String
    let message: String
    let imageName: String
    let time: String
}
