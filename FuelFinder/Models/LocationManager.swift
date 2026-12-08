//
//  LocationManager.swift
//  FuelFinder
//
//  Created by Adithya Anupama on 2026-12-08.
//

import Foundation
import CoreLocation
import Combine

class LocationManager: NSObject, CLLocationManagerDelegate {

    private let manager = CLLocationManager()

    @Published var location: CLLocation?

    override init(){
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        location = locations.first
    }

    func start(){
        manager.startUpdatingLocation()
    }
    func stop(){
        manager.stopUpdatingLocation()
    }
}
