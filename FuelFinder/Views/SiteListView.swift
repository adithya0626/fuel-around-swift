//
//  SiteListView.swift
//  FuelFinder
//
//  Created by Adithya Anupama on 2026-12-08.
//

import SwiftUI

struct SiteListView: View {

    @StateObject private var model = Model()
    @State private var showFilters = false
    @State private var draftMaxDistanceMiles: Double = 5.0
    @State private var draftSortByPrice: Bool = false

    private var isPremiumSelected : Bool {
        return (model.selectedFuel == .e5 || model.selectedFuel == .sdv)
    }

    private func toggleFavourite(siteId: String){
        model.toggleFavourite(siteId: siteId)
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
                            NavigationLink {
                                SiteMapView(title: site.displayBrand, id: site.id, coordinate: site.geoLocation.coordinate, favourite: model.isFavourite(siteId: site.id), onToggleFavourite: toggleFavourite(siteId:))
                            } label: {
                                SiteView(model: model.rowModel(for: site))
                            }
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
            .navigationTitle("Fuel Around")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        model.showFavourites.toggle()
                    } label: {
                        Image(systemName: model.showFavourites ? "star.fill" : "star").foregroundStyle(.yellow, .secondary)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        draftMaxDistanceMiles = model.maxDistanceMiles
                        draftSortByPrice = model.sortByPrice
                        showFilters = true
                    } label: {
                        Label("Filters", systemImage: "slider.horizontal.3")
                    }
                    .disabled(!model.hasLocation)
                }
            }
            .task {
                if !model.didLoadOnce {
                    await model.load()
                }
            }
        }
        .sheet(isPresented: $showFilters) {
            NavigationStack {
                VStack {
                    FilterView(maxDistanceMiles: $draftMaxDistanceMiles, sortByPrice: $draftSortByPrice)
                }
                .navigationTitle("Filters")
                .toolbar{
                    ToolbarItem(placement: .cancellationAction) {
                        Button (role: .cancel) {
                            showFilters = false
                        } label : {
                            Label("Cancel", systemImage: "xmark")
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button (
                            role: .confirm
                        ) {
                            model.maxDistanceMiles = draftMaxDistanceMiles
                            model.sortByPrice = draftSortByPrice
                            showFilters = false
                        } label : {
                            Label("Select", systemImage: "checkmark")
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    SiteListView()
}
