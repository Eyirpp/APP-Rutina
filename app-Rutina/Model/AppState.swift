//
//  AppState.swift
//  app-Rutina
//
//  Created by Alumno on 17/10/26.
//



import Foundation
import Observation

@MainActor
@Observable
final class AppState {

    var auraPoints: Int {
        didSet {
            UserDefaults.standard.set(auraPoints, forKey: "auraPoints")
        }
    }

    var userPosts: Int {
        didSet {
            UserDefaults.standard.set(userPosts, forKey: "userPosts")
        }
    }

    init() {
        self.auraPoints = UserDefaults.standard.integer(forKey: "auraPoints")
        self.userPosts = UserDefaults.standard.integer(forKey: "userPosts")
    }

    func addAuraPoints(_ points: Int) {
        auraPoints += points
    }

    func removeAuraPoints(_ points: Int) {
        auraPoints = max(0, auraPoints - points)
    }

    func addPost() {
        userPosts += 1
    }
}
