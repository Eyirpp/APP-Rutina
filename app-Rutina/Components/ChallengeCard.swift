//
//  ChallengeCard.swift
//  app-Rutina
//
//  Created by Alumno on 26/09/26.
//

import SwiftUI

struct ChallengeCard: View {

    let title: String
    let description: String
    let points: Int

    var body: some View {

        AppCard {

            VStack(alignment: .leading, spacing: 8) {

                Text(title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.black)

                Text(description)
                    .font(.system(size: 14))
                    .foregroundStyle(.gray)

                HStack {

                    Text("\(points) Aura 🔥")
                        .font(.system(size: 13, weight: .medium))

                    Spacer()

                    Image(systemName: "chevron.right")
                }
            }
        }
    }
}
