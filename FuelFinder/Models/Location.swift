//
//  Location.swift
//  FuelFinder
//
//  Created by Adithya Anupama on 2026-12-08.
//

import Foundation

struct Location: Decodable {

    let latitude: Double
    let longitude: Double

    private enum CodingKeys: String, CodingKey {
        case latitude
        case longitude
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        func decodeDouble(_ key: CodingKeys) throws -> Double {
            if let doubleValue = try? container.decode(Double.self, forKey: key) {
                return doubleValue
            }
            if let stringValue = try? container.decode(String.self, forKey: key),
               let doubleFromString = Double(stringValue) {
                return doubleFromString
            }
            throw DecodingError.dataCorruptedError(
                forKey: key,
                in: container,
                debugDescription: "Cannot decode \(key.stringValue) as Double or String"
            )
        }

        latitude = try decodeDouble(.latitude)
        longitude = try decodeDouble(.longitude)
    }
}
