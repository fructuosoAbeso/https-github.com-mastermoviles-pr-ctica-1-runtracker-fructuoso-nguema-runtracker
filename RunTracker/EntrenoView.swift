import SwiftUI
import MapKit

struct EntrenoView: View {
    @StateObject private var tracking = TrackingManager()
    @State private var isRunning = false
    @State private var mainMetric: String = "Distancia"
    @State private var isPressing = false
    
    var body: some View {
        VStack(spacing: 15) {
            // PANEL AVANZADO
            VStack {
                Text(mainMetric.uppercased())
                    .font(.caption)
                    .tracking(2)
                    .foregroundColor(.secondary)
                
                Text(getMainValue())
                    .font(.system(size: 55, weight: .black, design: .rounded))
                    .foregroundColor(.primary)
            }
            .padding(.top)
            .animation(.spring(), value: mainMetric)

            // MATRIZ DE MÉTRICAS
            HStack(spacing: 10) {
                MetricView(title: "Distancia", value: String(format: "%.2f km", tracking.distance / 1000))
                    .onTapGesture { withAnimation { mainMetric = "Distancia" } }
                    
                MetricView(title: "Tiempo", value: formattedTime(tracking.seconds))
                    .onTapGesture { withAnimation { mainMetric = "Tiempo" } }
                    
                MetricView(title: "PPM", value: String(format: "%.0f", tracking.cadence))
                    .onTapGesture { withAnimation { mainMetric = "PPM" } }
                    
                MetricView(title: "Kcal", value: "\(calcularCalorias())")
                    .onTapGesture { withAnimation { mainMetric = "Kcal" } }
            }
            .padding(.horizontal)
    
            // MAPA
            Map(coordinateRegion: $tracking.region, showsUserLocation: true)
                .cornerRadius(15)
                .padding(.horizontal)
            
            // BOTÓN
            VStack(spacing: 8) {
                Button(action: {
                    if !isRunning {
                        tracking.startTracking()
                        isRunning = true
                    } else {
                        tracking.pauseTracking()
                        isRunning = false
                    }
                }) {
                    Text(isRunning ? "Pausar" : "Iniciar Entreno")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isRunning ? Color.orange : Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(15)
                        .scaleEffect(isPressing ? 0.85 : 1.0)
                }
                .simultaneousGesture(
                    LongPressGesture(minimumDuration: 2.0)
                        .onChanged { pressing in
                            withAnimation(.easeInOut(duration: 0.2)) {
                                self.isPressing = pressing
                            }
                        }
                        .onEnded { _ in
                            if isRunning || tracking.seconds > 0 {
                                let kcal = calcularCalorias()
                                tracking.guardarEntreno(calorias: kcal)
                                tracking.pauseTracking()
                                isRunning = false
                                isPressing = false
                                print("Entreno guardado!")
                            }
                        }
                )
                
                Text(isRunning ? "Mantén pulsado para finalizar" : "Pulsa para empezar")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
    }
    
    // --- FUNCIONES DE AYUDA ---
    
    func getMainValue() -> String {
        switch mainMetric {
        case "Distancia": return String(format: "%.2f km", tracking.distance / 1000)
        case "Tiempo": return formattedTime(tracking.seconds)
        case "PPM": return String(format: "%.0f", tracking.cadence)
        case "Kcal": return "\(calcularCalorias())"
        default: return ""
        }
    }

    func calcularCalorias() -> Int {
        let pesoGuardado = UserDefaults.standard.string(forKey: "perfil_peso") ?? "70"
        let peso = Double(pesoGuardado) ?? 70.0
        return Int(peso * (tracking.distance / 1000))
    }

    func formattedTime(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
} // AQUÍ TERMINA EntrenoView

// --- SUBVISTAS (FUERA DE EntrenoView) ---

struct MetricView: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 5) {
            Text(title)
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.headline)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity, minHeight: 65)
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 2)
    }
}
