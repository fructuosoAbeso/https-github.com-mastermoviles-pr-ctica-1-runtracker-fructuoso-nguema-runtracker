//
//  DetalleEntrenoView.swift
//  RunTracker
//
//  Created by Fructuoso on 18/2/26.
//

import SwiftUI
import MapKit

struct DetalleEntrenoView: View {
    let entreno: Entreno
    
    // Estado para que el mapa se encuadre en la ruta guardada
    @State private var region: MKCoordinateRegion

    init(entreno: Entreno) {
        self.entreno = entreno
        // Centramos el mapa en el inicio de la ruta o en una ubicación por defecto
        let centro = entreno.ruta.first?.coordinate ?? CLLocationCoordinate2D(latitude: 38.2635, longitude: -0.7013)
        _region = State(initialValue: MKCoordinateRegion(
            center: centro,
            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        ))
    }

    var body: some View {
        VStack(spacing: 0) {
            // MAPA CON LA RUTA (Solo lectura)
            Map(coordinateRegion: $region, annotationItems: entreno.ruta) { punto in
                MapMarker(coordinate: punto.coordinate, tint: .blue)
            }
            .frame(height: 300)
            .ignoresSafeArea(edges: .top)

            // DATOS DETALLADOS
            List {
                Section(header: Text("Estadísticas Finales")) {
                    InfoRow(label: "Distancia total", value: String(format: "%.2f km", entreno.distancia / 1000), icon: "road.lanes")
                    InfoRow(label: "Tiempo invertido", value: formattedTime(entreno.duracion), icon: "clock")
                    InfoRow(label: "Ritmo medio", value: calcularRitmo(dist: entreno.distancia, seg: entreno.duracion), icon: "speedometer")
                    InfoRow(label: "Cadencia media", value: "\(Int(entreno.cadenciaMedia)) ppm", icon: "waveform.path.ecg")
                    InfoRow(label: "Calorías", value: "\(entreno.calorias) kcal", icon: "flame.fill")
                }
            }
            .listStyle(InsetGroupedListStyle())
        }
        .navigationTitle("Resumen de Carrera")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // Funciones de formato dentro del detalle
    func formattedTime(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds/60, seconds%60)
    }
    
    func calcularRitmo(dist: Double, seg: Int) -> String {
        guard dist > 0 else { return "0:00" }
        let ritmoMinutos = (Double(seg) / 60.0) / (dist / 1000.0)
        let min = Int(ritmoMinutos)
        let s = Int((ritmoMinutos - Double(min)) * 60)
        return String(format: "%d:%02d min/km", min, s)
    }
}

// Subvista para las filas de información
struct InfoRow: View {
    let label: String
    let value: String
    let icon: String
    var body: some View {
        HStack {
            Label(label, systemImage: icon)
            Spacer()
            Text(value).bold()
        }
    }
}
