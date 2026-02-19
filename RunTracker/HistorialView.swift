import SwiftUI

struct HistorialView: View {
    @State private var entrenos: [Entreno] = []
    
    var body: some View {
        NavigationView {
            List {
                if entrenos.isEmpty {
                    Text("No hay entrenos guardados").foregroundColor(.secondary).italic()
                } else {
                    ForEach(entrenos) { e in
                        // Usamos la función de formato que ahora está dentro del scope
                        NavigationLink(destination: DetalleEntrenoView(entreno: e)) {
                            VStack(alignment: .leading, spacing: 5) {
                                Text(formattedDate(e.fecha)).font(.headline)
                                HStack {
                                    Label(String(format: "%.2f km", e.distancia / 1000), systemImage: "figure.run")
                                    Spacer()
                                    Label(formattedTime(e.duracion), systemImage: "timer")
                                }
                                .font(.subheadline).foregroundColor(.secondary)
                            }
                        }
                    }
                    .onDelete(perform: eliminarEntreno)
                }
            }
            .navigationTitle("Mis Carreras")
            .toolbar { EditButton() }
            .onAppear(perform: cargarEntrenos)
        }
    }

    // --- FUNCIONES DE SOPORTE DENTRO DEL SCOPE ---
    
    func cargarEntrenos() {
        if let data = UserDefaults.standard.data(forKey: "historial_entrenos"),
           let decoded = try? JSONDecoder().decode([Entreno].self, from: data) {
            entrenos = decoded.sorted { $0.fecha > $1.fecha }
        }
    }
    
    func eliminarEntreno(at offsets: IndexSet) {
        entrenos.remove(atOffsets: offsets)
        if let encoded = try? JSONEncoder().encode(entrenos) {
            UserDefaults.standard.set(encoded, forKey: "historial_entrenos")
        }
    }
    
    func formattedDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateStyle = .short
        f.timeStyle = .short
        return f.string(from: date)
    }
    
    func formattedTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}
