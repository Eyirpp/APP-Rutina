//
//  ChallengeCompletionView.swift
//  app-Rutina
//
//  Created by Alumno on 17/10/26.
//

import SwiftUI

struct ChallengeCompletionView: View {
    @Binding var completed: Bool
    
    var body: some View {
        Toggle("Reto completado", isOn: $completed)
            .tint(.green)
            .foregroundStyle(.white)
            .padding()
    }
}
/*
 Esta es una vista pequena e independiente que muestra un interruptor para indicar si el reto esta completo
 
 estamos trabajando con
 @Binding
 que nos permite que una vista hija lea y modifique un va;or que pertenece a otra vista , no crea una cpia independiente
 trabaja con el valor conectado desde la vista padre
 
 
 */
