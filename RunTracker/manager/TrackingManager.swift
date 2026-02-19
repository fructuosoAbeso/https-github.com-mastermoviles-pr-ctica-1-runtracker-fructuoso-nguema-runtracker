
import Foundation
import CoreLocation
import CoreMotion
import MapKit
import AVFoundation

// MARK: - Modelos
struct TrackPoint: Identifiable, Codable {
    var id = UUID()
    let latitude: Double
    let longitude: Double
    var coordinate: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: latitude, longitude: longitude) }
    init(from coordinate: CLLocationCoordinate2D) {
        self.latitude = coordinate.latitude
        self.longitude = coordinate.longitude
    }
}

// MARK: - Gestor de Seguimiento
class TrackingManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    private let motionActivityManager = CMMotionActivityManager()
    private let pedometer = CMPedometer()
    private let synthesizer = AVSpeechSynthesizer()
    
    @Published var region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 38.2635, longitude: -0.7013), span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005))
    @Published var routeCoordinates: [TrackPoint] = []
    @Published var distance: Double = 0
    @Published var cadence: Double = 0
    @Published var currentActivity: String = "Quieto"
    @Published var seconds: Int = 0
    
    private var timer: Timer?
    private var lastLocation: CLLocation?
    private var lastVozSeconds: Int = 0 // Para no repetir el aviso cada segundo

    override init() {
        super.init()
        locationManager.delegate = self
        configurarPrecision()
        locationManager.requestWhenInUseAuthorization()
        locationManager.allowsBackgroundLocationUpdates = true
        locationManager.pausesLocationUpdatesAutomatically = false
        locationManager.showsBackgroundLocationIndicator = true
    }
    
    func configurarPrecision() {
        let precision = UserDefaults.standard.string(forKey: "opciones_gpsPrecision") ?? "Óptima"
        switch precision {
            case "Baja": locationManager.desiredAccuracy = kCLLocationAccuracyThreeKilometers
            case "Media": locationManager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
            default: locationManager.desiredAccuracy = kCLLocationAccuracyBest
        }
    }
    
    
    func pauseTracking() {
        // 1. Detenemos el GPS primero
        locationManager.stopUpdatingLocation()
        
        // 2. Detenemos el Timer de forma segura
        timer?.invalidate()
        timer = nil
        
        // 3. Detenemos sensores de movimiento con seguridad
        if CMMotionActivityManager.isActivityAvailable() {
            motionActivityManager.stopActivityUpdates()
        }
        
        // El podómetro es el que suele causar el crash si no se para con cuidado
        if CMPedometer.isStepCountingAvailable() {
            pedometer.stopUpdates()
        }
        
        // 4. Marcamos el estado final
        DispatchQueue.main.async {
            self.currentActivity = "Pausado"
        }
    }
    
    // Función de Voz Integrada
    func avisarRitmoBajo() {
        let utterance = AVSpeechUtterance(string: "Ritmo bajo, acelera un poco")
        utterance.voice = AVSpeechSynthesisVoice(language: "es-ES")
        utterance.rate = 0.5
        synthesizer.speak(utterance)
    }

    func startTracking() {
        routeCoordinates = []
        distance = 0; seconds = 0; cadence = 0; lastLocation = nil
        locationManager.startUpdatingLocation()
        startTimer()
        monitorActivity()
        startPedometer()
    }

    

    private func monitorActivity() {
        if CMMotionActivityManager.isActivityAvailable() {
            motionActivityManager.startActivityUpdates(to: .main) { [weak self] activity in
                guard let self = self, let activity = activity else { return }
                DispatchQueue.main.async {
                    if activity.running { self.currentActivity = "Corriendo" }
                    else if activity.walking { self.currentActivity = "Caminando" }
                    else { self.currentActivity = "Quieto" }
                }
            }
        }
    }
    
    
    private func startPedometer() {
        if CMPedometer.isStepCountingAvailable() {
            pedometer.startUpdates(from: Date()) { [weak self] data, _ in
                // Al usar 'guard let self = self', 'self' ya es seguro y no opcional
                guard let self = self, let data = data else { return }
                
                DispatchQueue.main.async {
                    let mins = Double(self.seconds) / 60.0
                    if mins > 0 {
                        // Eliminamos el '!' después de self
                        self.cadence = data.numberOfSteps.doubleValue / mins
                        
                        // Verificación de ritmo bajo para el punto de voz
                        if self.cadence < 140 && self.seconds > 30 && (self.seconds - self.lastVozSeconds > 60) {
                            self.avisarRitmoBajo()
                            self.lastVozSeconds = self.seconds
                        }
                    }
                }
            }
        }
    }
   
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        let autoPauseEnabled = UserDefaults.standard.bool(forKey: "opciones_autoPause")
        if autoPauseEnabled && location.speed < 0.5 { return }
        
        DispatchQueue.main.async {
            self.region.center = location.coordinate
            self.routeCoordinates.append(TrackPoint(from: location.coordinate))
        }
        if let last = lastLocation { distance += location.distance(from: last) }
        lastLocation = location
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            self.seconds += 1
        }
        WatchConnector.shared.enviarDatos(distancia: "\(distance)", tiempo: "\(seconds)")
    }
    
    // Asegúrate de que incluya (calorias: Int)
    func guardarEntreno(calorias: Int) {
        // Forzamos que el proceso de guardado ocurra en el hilo principal
        DispatchQueue.main.async {
            let nuevo = Entreno(
                fecha: Date(),
                distancia: self.distance,
                duracion: self.seconds,
                cadenciaMedia: self.cadence,
                calorias: calorias,
                ruta: self.routeCoordinates
            )
            
            var historial = self.cargarHistorial()
            historial.append(nuevo)
            
            if let encoded = try? JSONEncoder().encode(historial) {
                UserDefaults.standard.set(encoded, forKey: "historial_entrenos")
                print("Guardado con éxito")
            }
        }
    }
    
   
    func cargarHistorial() -> [Entreno] {
        if let data = UserDefaults.standard.data(forKey: "historial_entrenos"),
           let decoded = try? JSONDecoder().decode([Entreno].self, from: data) {
            return decoded
        }
        return []
    }
}
