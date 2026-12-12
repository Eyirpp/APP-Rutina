//
//  SectionTitle.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//

import SwiftUI

struct SectionTitle: View {

    let title: String

    var body: some View {

        HStack {

            Text(title)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.black)

            Spacer()
        }
    }
}
