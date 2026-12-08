//
//  LocationMode.swift
//  FuelFinder
//
//  Created by Adithya Anupama on 2026-12-09.
//

import CoreLocation

enum LocationMode: Equatable {
    case device
    case manual(CLLocation)
}
