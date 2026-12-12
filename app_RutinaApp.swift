//
//  app_RutinaApp.swift
//  app-Rutina
//
//  Created by Alumno on 12/09/26.
//
import SwiftUI
import SwiftData

@main
struct app_RutinaApp: App {

    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(appState)
        }
        .modelContainer(for: [Challenge.self, Post.self, Comment.self])
    }
}
