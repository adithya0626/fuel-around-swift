//
//  SiteListView.swift
//  FuelFinder
//
//  Created by Adithya Anupama on 2026-12-08.
//

import SwiftUI

struct SiteListView: View {

    @StateObject private var model = Model()

    var body: some View {
        NavigationStack {
            VStack {
                HStack{
                    Text("Fuel:")
                    Picker("Fuel", selection: $model.selectedFuel) {
                        ForEach(FuelType.allCases) {
                            fuel in Text(fuel.rawValue)
                        }
                    }
                    .pickerStyle(.automatic)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal)
                let sites = model.displayedSites
                List {
                    ForEach(sites) { site in
                        SiteView(model: model.rowModel(for: site))
                    }
                }
                .listStyle(.plain)
                .refreshable {
                    await model.load(force: true)
                }
            }
            .task {
                if !model.didLoadOnce {
                    await model.load()
                }
            }
        }
    }
}

#Preview {
    SiteListView()
}
