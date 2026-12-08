//
//  PriceBracket.swift
//  FuelFinder
//
//  Created by Adithya Anupama on 2026-12-09.
//

import SwiftUI

enum  PriceBracket  {
    case low
    case mid
    case high

    var colour: Color {
        switch self {
        case .low: .green
        case .mid: .primary
        case .high: .red
        }
    }
}
