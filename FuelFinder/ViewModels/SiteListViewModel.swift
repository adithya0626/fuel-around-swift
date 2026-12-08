//
//  SiteListViewModel.swift
//  FuelFinder
//
//  Created by Adithya Anupama on 2026-12-09.
//

import SwiftUI
import CoreLocation
import Combine

extension SiteListView {

    final class Model: ObservableObject {

        //MARK: Observable State
        @Published var sites: [Site] = []
        @Published var searchText = ""
        @Published private(set) var isLoading = false
        @Published private(set) var didLoadOnce = false
        @Published var locationMode: LocationMode = .device

        @AppStorage("maxDistanceMiles")
        var maxDistanceMiles: Double = 5.0
        @AppStorage("sortByPrice")
        var sortByPrice = false
        @AppStorage("showFavourites")
        var showFavourites = false

        @AppStorage("selectedFuel")
        private var selectedFuelRaw: String = FuelType.e10.rawValue
        var selectedFuel: FuelType {
            get {
                FuelType(rawValue: selectedFuelRaw) ?? .e10
            }
            set {
                selectedFuelRaw = newValue.rawValue
            }
        }

        @AppStorage("favouriteSiteIds")
        private var favouriteSiteIdsData: Data = Data()
        private var favourites : Set<String>{
            get {
                (try? JSONDecoder().decode(Set<String>.self, from: favouriteSiteIdsData)) ?? []
            }
            set {
                favouriteSiteIdsData = (try? JSONEncoder().encode(newValue)) ?? Data()
            }
        }

        func toggleFavourite(siteId: String){
            var set = favourites

            if set.contains(siteId){
                set.remove(siteId)
            } else {
                set.insert(siteId)
            }
            favourites = set
            objectWillChange.send()
        }

        func isFavourite(siteId: String) -> Bool {
            return favourites.contains(siteId)
        }

        //MARK: Dependencies
        private let service = SiteService()
        private let locationManager = LocationManager()

        //MARK: Location handling
        private var location : CLLocation? {
            get {
                switch locationMode {
                case .device:
                    return locationManager.location
                case .manual(let location):
                    return location
                }
            }
        }
        var hasLocation: Bool { location != nil }
        func useDeviceLocation() {
            locationMode = .device
            locationManager.start()
        }
        func useManualLocation(_ location: CLLocation) {
            locationMode = .manual(location)
            locationManager.stop()
        }
        private func distance(to site: Site) -> CLLocationDistance? {
            return location?.distance(from: site.geoLocation)
        }

        // MARK: Filter and sort
        var displayedSites: [Site] {

            //can't show nearby sites if there is no location
            if !hasLocation {return []}

            //get distance in metres
            let maxDistance : CLLocationDistance = maxDistanceMiles * 1609.34

            //array for filtered sites
            var filteredSites = [Site]()

            for site in sites {

                //does the site have the selected fuel
                if site.price(selectedFuel: selectedFuel) == nil { continue }

                //has the user searched for a brand and does it match
                if !searchText.isEmpty && !site.displayBrand.lowercased().localizedCaseInsensitiveContains(searchText) { continue }

                //is the user choosing to show favourites and is the site a favourite
                if showFavourites && !isFavourite(siteId: site.id) { continue }

                //can the distance be calculated
                guard let distance = distance(to: site) else { continue }

                //is it close enough, or a favourite
                if distance > maxDistance && !showFavourites { continue }

                //made it through all the filters, add the site to the list
                filteredSites.append(site)
            }

            //these functions force unwrap optionals we know to have values in the context of the filtered sites
            //it's safer to keep them here to avoid them being called in some other context where they could fail
            func byDistance(firstSite: Site, secondSite: Site) -> Bool {
                return distance(to: firstSite)! < distance(to: secondSite)!
            }

            func byPrice(firstSite: Site, secondSite: Site) -> Bool {
                return firstSite.price(selectedFuel: selectedFuel)! < secondSite.price(selectedFuel: selectedFuel)!
            }

            //sort and return the filtered site
            return filteredSites.sorted(by: sortByPrice ? byPrice : byDistance)
        }

        //MARK: - Pricing
        //cached price ranges (by fuel)
        private var fuelPriceRanges = [FuelType : ClosedRange<Double>?]()
        //cached price points (by fuel)
        private var lowerThirdPricePoint = [FuelType : Double?]()
        private var upperThirdPricePoint = [FuelType : Double?]()
        private var priceRangeForSelectedFuel : ClosedRange<Double> {

            guard !displayedSites.isEmpty else {
                return 1...2   // safe dummy range while loading
            }

            //note that fuelPriceRanges[selectedFuel] needs unwrapping twice
            //if you were to declare the type of a variable for fuelPriceRanges[selectedFuel] it would be ClosedRange<Double>??
            //this is because there could be no key/value pair in the dictionary, and if there is, the value could be nil
            if let cachedRange : ClosedRange<Double>? = fuelPriceRanges[selectedFuel] {
                //if we're here, then there was an optional value for the key
                if let cachedRange : ClosedRange<Double>{
                    //if we're here, the value for the key was not nil
                    return cachedRange
                }
            }

            var min = displayedSites[0].price(selectedFuel: selectedFuel)!
            var max = min

            for site in displayedSites {
                if let price = site.price(selectedFuel: selectedFuel){
                    if price < min {
                        min = price
                    }
                    if price > max {
                        max = price
                    }
                }
            }

            fuelPriceRanges[selectedFuel] = min...max
            return min...max
        }
        func bracket(for price: Double?) -> PriceBracket {
            guard let price else {return .mid}
            //get the existing price bracket for this fuel, or calculate it if needed
            lowerThirdPricePoint[selectedFuel] = lowerThirdPricePoint[selectedFuel] ?? ((priceRangeForSelectedFuel.upperBound -
                priceRangeForSelectedFuel.lowerBound) / 3.0) + priceRangeForSelectedFuel.lowerBound
            upperThirdPricePoint[selectedFuel] = upperThirdPricePoint[selectedFuel] ?? priceRangeForSelectedFuel.upperBound -
                ((priceRangeForSelectedFuel.upperBound - priceRangeForSelectedFuel.lowerBound) / 3.0)
            if (price < lowerThirdPricePoint[selectedFuel]!!) {
                return .low
            }
            if (price > upperThirdPricePoint[selectedFuel]!!){
                return.high
            }
            return .mid
        }

        //MARK: Networking
        private var lastLoad : Date? = nil
        @MainActor
        func load(force: Bool = false) async {

            guard !isLoading else {return}

            let refreshInterval : TimeInterval = 30 * 60
            if !force, let lastLoad, Date().timeIntervalSince(lastLoad) < refreshInterval {
                return //data has been recently refreshed, don't refresh so soon
            }

            isLoading = true
            defer {isLoading = false} //future proofing for potential throwing logic

            let newSites =  await service.fetchAllSites()

            //clear cache
            for key in fuelPriceRanges.keys {
                fuelPriceRanges[key] = nil
            }

            sites = newSites
            didLoadOnce = true
            lastLoad = Date.now
        }

        //MARK: Row data
        func rowModel(for site: Site) -> SiteView.Model {
            SiteView.Model(
                site: site,
                fuelType: selectedFuel,
                priceRange: bracket(for: site.price(selectedFuel: selectedFuel)),
                distance: distance(to: site),
                favourite: isFavourite(siteId: site.id)
            )
        }
    }
}
