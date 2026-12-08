//
//  SiteListView.swift
//  FuelFinder
//
//  Created by Adithya Anupama on 2026-12-08.
//

import SwiftUI

struct SiteListView: View {

    @StateObject private var model = Model()

    private var isPremiumSelected : Bool {
        return (model.selectedFuel == .e5 || model.selectedFuel == .sdv)
    }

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
                ZStack {
                    List {
                        ForEach(sites) { site in
                            SiteView(model: model.rowModel(for: site))
                        }
                    }
                    .listStyle(.plain)
                    .refreshable {
                        await model.load(force: true)
                    }
                    if model.isLoading {
                        ProgressView("Finding nearby fuel…")
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(.ultraThinMaterial)
                            .allowsHitTesting(false) //allows scrolling
                    }
                    else if sites.isEmpty {
                        ContentUnavailableView(
                            "No petrol stations found",
                            systemImage: "fuelpump",
                            description: Text("Try increasing the distance" + (isPremiumSelected ? " or switching to regular fuel" : ""))
                        )
                    }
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
