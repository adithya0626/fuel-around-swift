//
//  SiteService.swift
//  FuelFinder
//
//  Created by Adithya Anupama on 2026-12-08.
//

import Foundation

class SiteService {

    private let endpoints = [
        "https://fuelprices.asconagroup.co.uk/newfuel.json", //Ascona
        "https://storelocator.asda.com/fuel_prices_data.json", //ASDA
        "https://fuelprices.esso.co.uk/latestdata.json", //Esso & Tesco
        "https://jetlocal.co.uk/fuel_prices_data.json", //Jet
        "https://devapi.krlpos.com/integration/live_price/krl", //Karan
        "https://www.morrisons.com/fuel-prices/fuel.json", //Morrisons
        "https://moto-way.com/fuel-price/fuel_prices.json", //Moto
        "https://fuel.motorfuelgroup.com/fuel_prices_data.json", //Motor Fuel Group
        "https://www.rontec-servicestations.co.uk/fuel-prices/data/fuel_prices_data.json", //Rontec
        "https://api.sainsburys.co.uk/v1/exports/latest/fuel_prices_data.json", //Sainsburys
        "https://www.sgnretail.uk/files/data/SGN_daily_fuel_prices.json", //SGN
        "https://www.shell.co.uk/fuel-prices-data.html", //Shell
        "https://www.tesco.com/fuel_prices/fuel_prices_data.json" //Tesco
    ]

    private let bpEndpoint = "https://www.bp.com/en_gb/united-kingdom/home/fuelprices/fuel_prices_data.json"

    private func fetchSites(for request: URLRequest) async -> [Site] {
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse,
                  (200..<300).contains(httpResponse.statusCode) else {
                print("Error in response from \(request.url?.host() ?? "Unknown host")")
                return []
            }
            let rootDict = try JSONDecoder().decode(SitesResponse.self, from: data)
            print("\(rootDict.stations.count) sites returned OK from \(request.url!.host!)")
            return rootDict.stations
        }
        catch is CancellationError {
            print("Request cancelled for \(request.url!)")
            return []
        }
        catch {
            print("Deserialisation error for \(request.url!): \(error)")
            return []
        }
    }

    private func fetchSites(from url: URL) async -> [Site] {
        let request = URLRequest(url: url)
        return await fetchSites(for: request)
    }

    private func fetchBpSites() async -> [Site] {
        if let url = URL(string: bpEndpoint) {
            var request = URLRequest(url: url)
            request.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10.15)", forHTTPHeaderField: "User-Agent")
            return await fetchSites(for: request)
        }
        return []
    }

    func fetchAllSites() async -> [Site] {
        await withTaskGroup(of: [Site].self) { group in
            for urlString in endpoints {
                if let url = URL(string: urlString) {
                    group.addTask{
                        await self.fetchSites(from: url)
                    }
                }
            }
            group.addTask{
                await self.fetchBpSites()
            }
            var allSites: [Site] = []
            for await sites in group {
                allSites.append(contentsOf: sites)
            }
            print("Found \(allSites.count) sites")
            return allSites
        }
    }
}
