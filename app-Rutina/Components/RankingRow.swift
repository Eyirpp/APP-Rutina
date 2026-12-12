//
//  RankingRow.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//

import SwiftUI

struct RankingRow: View {

    let position: Int
    let name: String
    let points: Int
    let imageName: String

    var body: some View {

        HStack(spacing: 15) {

            Text("\(position)")
                .font(.system(size: 18, weight: .bold))
                .frame(width: 30)

            UserAvatar(imageName: imageName)

            VStack(alignment: .leading) {

                Text(name)
                    .font(.system(size: 16, weight: .semibold))

                Text("\(points) Aura")
                    .font(.system(size: 13))
                    .foregroundStyle(.gray)
            }

            Spacer()
        }
    }
}
