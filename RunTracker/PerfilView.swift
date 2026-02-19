import SwiftUI

struct PerfilView: View {
    @State private var nombre = ""
    @State private var peso = ""
    @State private var seleccionSexo = "Hombre"
    @State private var mostrarAlerta = false // Para feedback al usuario
    
    let opcionesSexo = ["Hombre","Mujer","Otro"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Información Personal")) {
                    HStack {
                        Image(systemName: "person.fill").foregroundColor(.blue)
                        TextField("Nombre", text: $nombre)
                    }
                    
                    Picker("Sexo", selection: $seleccionSexo) {
                        ForEach(opcionesSexo, id: \.self) { Text($0) }
                    }
                    
                    HStack {
                        Image(systemName: "scalemass.fill").foregroundColor(.blue)
                        TextField("Peso (kg)", text: $peso)
                            .keyboardType(.decimalPad)
                    }
                }
                
                Section {
                    Button(action: {
                        guardarPerfil()
                        mostrarAlerta = true
                    }) {
                        Text("Actualizar Datos")
                            .bold()
                            .frame(maxWidth: .infinity)
                            .foregroundColor(.blue)
                    }
                }
                
                Section(footer: Text("Los datos de peso se utilizan para calcular con precisión las calorías quemadas durante el entreno.")) {
                    EmptyView()
                }
            }
            .navigationTitle("Mi Perfil")
            .onAppear(perform: cargarPerfil)
            .alert("Perfil Guardado", isPresented: $mostrarAlerta) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Tus datos han sido actualizados correctamente.")
            }
        }
    }
}

extension PerfilView {
    func guardarPerfil() {
        UserDefaults.standard.set(nombre, forKey: "perfil_nombre")
        UserDefaults.standard.set(seleccionSexo, forKey: "perfil_sexo")
        UserDefaults.standard.set(peso, forKey: "perfil_peso")
    }
    
    func cargarPerfil() {
        nombre = UserDefaults.standard.string(forKey: "perfil_nombre") ?? ""
        seleccionSexo = UserDefaults.standard.string(forKey: "perfil_sexo") ?? "Hombre"
        peso = UserDefaults.standard.string(forKey: "perfil_peso") ?? ""
    }
}
