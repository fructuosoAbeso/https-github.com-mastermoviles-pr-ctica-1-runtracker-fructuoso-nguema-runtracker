import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            
            EntrenoView()
                .tabItem {
                    Label("Entreno", systemImage: "figure.run")
                }
            
            HistorialView()
                .tabItem {
                    Label("Historial", systemImage: "list.bullet.clipboard")
                }
            
            PerfilView()
                .tabItem {
                    Label("Perfil", systemImage: "person.fill")
                }
            
            OpcionesView()
                .tabItem {
                    Label("Opciones", systemImage: "gearshape.fill")
                }
        }
        .accentColor(.blue) // color del tab seleccionado
    }
}

