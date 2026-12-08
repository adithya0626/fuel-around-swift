//
//  SiteViewModel.swift
//  FuelFinder
//
//  Created by Adithya Anupama on 2026-12-09.
//

import Foundation
import CoreLocation

extension SiteView {

    struct Model {

        let priceRange: PriceBracket
        let favourite: Bool
        let brand: String
        let fullAddress: String
        let formattedPrice: String
        let formattedDistance: String?

        init(site: Site, fuelType: FuelType, priceRange: PriceBracket, distance: CLLocationDistance?, favourite: Bool = false) {
            self.priceRange = priceRange
            self.favourite = favourite
            self.brand = site.displayBrand
            self.fullAddress = "\(site.address) \(site.postcode)"
            self.formattedPrice = site.formattedPrice(selectedFuel: fuelType)
            self.formattedDistance = Self.format(distance: distance)
        }

        private static func format(distance: CLLocationDistance?) -> String? {
            guard let distance else {return nil}
            if distance > 229 { //229m is ~250 yards
                return String(format: "%.2f miles", distance/1609.34)
            } else {
                return String(format: "%.0f yards", distance * 1.094)
            }
        }
    }
}
