//
//  AppCard.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//

import SwiftUI

struct AppCard<Content: View>: View {

    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {

        content
            .padding()
            .background(.white)
            .clipShape(
                RoundedRectangle(cornerRadius: 14)
            )
    }
}
