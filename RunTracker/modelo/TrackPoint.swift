//
//  TrackPoint.swift
//  RunTracker
//
//  Created by Fructuoso on 18/2/26.
//

import Foundation
import CoreLocation

struct TrackPoint: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
}
