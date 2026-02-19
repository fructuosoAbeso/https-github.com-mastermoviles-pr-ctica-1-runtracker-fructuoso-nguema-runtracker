//
//  WatchConnector.swift
//  RunTracker
//
//  Created by Fructuoso on 18/2/26.
//

import Foundation
import WatchConnectivity

class WatchConnector: NSObject, WCSessionDelegate, ObservableObject {
    static let shared = WatchConnector()
    
    override init() {
        super.init()
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }

    func enviarDatos(distancia: String, tiempo: String) {
        if WCSession.default.isReachable {
            let datos = ["dist": distancia, "time": tiempo]
            WCSession.default.sendMessage(datos, replyHandler: nil)
        }
    }

    // Funciones obligatorias del protocolo
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}
    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) { session.activate() }
}
