//
//  Entreno.swift
//  RunTracker
//
//  Created by Fructuoso on 18/2/26.
//

import Foundation

struct Entreno: Codable, Identifiable {
    var id = UUID()
    let fecha: Date
    let distancia: Double
    let duracion: Int
    let cadenciaMedia: Double
    let calorias: Int // Si esto no existía antes, causaba el crash
    let ruta: [TrackPoint]
}
