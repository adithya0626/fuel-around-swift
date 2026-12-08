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
    }
}
