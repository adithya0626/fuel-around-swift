//
//  SiteView.swift
//  FuelFinder
//
//  Created by Adithya Anupama on 2026-12-09.
//

import SwiftUI

struct SiteView: View {

    let model : Model

    var body : some View {
        HStack {
            Image(systemName: model.favourite ? "star.fill" : "star")
                .foregroundStyle(model.favourite ? .yellow : .primary)
                .accessibilityHidden(!model.favourite)
                .accessibilityLabel(Text("Favourite"))
            VStack(alignment: .leading) {
                Text(model.brand)
                    .font(.headline)
                Text(model.fullAddress)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text(model.formattedPrice)
                    .font(.subheadline)
                    .foregroundStyle( model.priceRange.colour)
                if let distance = model.formattedDistance {
                    Text(distance)
                        .font(.caption)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview ("Favourite low price, light"){
    let model = SiteView.Model(site: .preview, fuelType: .e10, priceRange: .low, distance: 13546, favourite: true)
    SiteView(model: model).padding()
}

#Preview ("Non-favourite high price, dark"){
    let model = SiteView.Model(site: .preview, fuelType: .e10, priceRange: .high, distance: 130)
    SiteView(model: model).padding().preferredColorScheme(.dark)
}
