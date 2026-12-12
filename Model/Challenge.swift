//
//  Challenge.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//



import Foundation
import SwiftData

@Model
class Challenge {

    var retoID: Int=0

    var title: String
    var challengeDescription: String
    var points: Int
    var category: String
    var completed: Bool

    // ID del registro creado en la API
    var apiRecordID: String?

    init(
        retoID: Int = 0,
        title: String,
        description: String,
        points: Int,
        category: String,
        completed: Bool = false,
        apiRecordID: String? = nil
    ) {

        self.retoID = retoID
        self.title = title
        self.challengeDescription = description
        self.points = points
        self.category = category
        self.completed = completed
        self.apiRecordID = apiRecordID
    }
}
