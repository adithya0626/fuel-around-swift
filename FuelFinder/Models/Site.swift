import CoreLocation

enum FuelType: String, CaseIterable, Identifiable {
    case e10 = "Petrol (E10)"
    case e5 = "Premium Petrol (E5)"
    case b7 = "Diesel (B7)"
    case sdv = "Premium Diesel"

    var id: Self { self }
}

struct Prices: Decodable {
    let e10: Double?
    let b7: Double?
    let e5: Double?
    let sdv: Double?

    enum CodingKeys: String, CodingKey {
        case e10 = "E10"
        case b7 = "B7"
        case e5 = "E5"
        case sdv = "SDV"
    }
}

struct Site: Identifiable, Decodable {

    let id: String
    private let brand: String
    let address: String
    let postcode: String
    private let location: Location
    private let prices: Prices

    enum CodingKeys: String, CodingKey {
        case id = "site_id"
        case brand
        case address
        case postcode
        case location
        case prices
    }
}

extension Site {

    /**
     Provides the location of the site as a CLLocation object
     */
    var geoLocation : CLLocation {
        return CLLocation(latitude: location.latitude, longitude: location.longitude)
    }

    /**
     Determines if the site has this fuel
     - Parameter selectedFuel: the type of fuel
     - Returns true if the site has the fuel, false otherwise
     */
    func hasFuel(type: FuelType) -> Bool {
        return price(selectedFuel: type) != nil
    }


    /**
     Determines the price for a given type of fuel at this site
     - Parameter selectedFuel: the type of fuel
     - Returns the price as a double, in pence
     */
    func price(selectedFuel: FuelType) -> Double? {
        return switch selectedFuel {
        case .e10:
            prices.e10
        case .b7:
            prices.b7
        case .e5:
            prices.e5
        case .sdv:
            prices.sdv
        }
    }

    /**
     Some retailers use all capitals for the brand name, this method changes the name to title case
     */
    var displayBrand: String {
        if brand == "SHELL" {return "Shell"}
        if brand == "TESCO" {return "Tesco"}
        return brand
    }

    /**
     Provides the price formatted in pence, as it would appear at the pump, e.g., 132.9p
     - Parameter selectedFuel: the type of fuel
     - Returns a formatted String with the price in pence, to 1 decimal place
     */
    func formattedPrice(selectedFuel: FuelType) -> String
    {
        let price = price(selectedFuel: selectedFuel)
        guard let price else {return "N/A"}
        return String(format: "%.1fp", price)
    }

}

struct SitesResponse: Decodable {
    let stations: [Site]
}

#if DEBUG
extension Site {
    static let preview: Site = {
        let json = """
        {
              "site_id": "gcqfn1wd5k4j",
              "brand": "Asda",
              "address": "Abbey Park - North London Road, Coventry",
              "postcode": "CV3 4AR",
              "location": {
                "latitude": 52.3914,
                "longitude": -1.4868
              },
              "prices": {
                "E10": 128.7,
                "B7": 136.7
              }
            }
"""
        let data = Data(json.utf8)
        return try! JSONDecoder().decode(Site.self, from: data)
    }()
}
#endif
