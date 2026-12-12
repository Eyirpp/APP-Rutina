//
//  AppBackground.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
// usar fondo de la aplicacion sin repetir en todas las vistas

import SwiftUI

struct AppBackground<Content: View>: View {

    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        ZStack {
            
            Color("AppPurple")
                .ignoresSafeArea()
            
            content
        }
    }
}

#Preview {
    AppBackground {
        Text("Prueba")
            .foregroundStyle(.white)
    }
}
