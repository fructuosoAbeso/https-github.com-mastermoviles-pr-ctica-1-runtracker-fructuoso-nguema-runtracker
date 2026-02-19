import SwiftUI

struct OpcionesView: View {
    @State private var autoPause = false
    @State private var gpsPrecision = "Óptima"
    @State private var mostrarAlerta = false
    let precisiones = ["Baja","Media","Óptima"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("GPS"), footer: Text("La precisión óptima consume más batería pero es necesaria para Elche y zonas urbanas.")) {
                    Picker("Precisión", selection: $gpsPrecision) {
                        ForEach(precisiones, id: \.self) { Text($0) }
                    }.pickerStyle(SegmentedPickerStyle())
                }
                
                Section(header: Text("Sensores")) {
                    Toggle(isOn: $autoPause) {
                        Label("Auto-pausa", systemImage: "pause.circle.fill")
                    }
                }
                
                Section {
                    Button(action: {
                        guardarOpciones()
                        mostrarAlerta = true
                    }) {
                        Text("Guardar Ajustes")
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                }
            }
            .navigationTitle("Ajustes")
            .onAppear(perform: cargarOpciones)
            .alert("Ajustes Guardados", isPresented: $mostrarAlerta) {
                Button("Entendido", role: .cancel) { }
            }
        }
    }
}

extension OpcionesView {
    func guardarOpciones() {
        UserDefaults.standard.set(autoPause, forKey: "opciones_autoPause")
        UserDefaults.standard.set(gpsPrecision, forKey: "opciones_gpsPrecision")
        
        // Notificamos al sistema que los ajustes han cambiado
        NotificationCenter.default.post(name: NSNotification.Name("AjustesCambiados"), object: nil)
    }
    
    func cargarOpciones() {
        autoPause = UserDefaults.standard.bool(forKey: "opciones_autoPause")
        gpsPrecision = UserDefaults.standard.string(forKey: "opciones_gpsPrecision") ?? "Óptima"
    }
}
