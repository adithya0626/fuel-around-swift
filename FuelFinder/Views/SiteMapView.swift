import SwiftUI
import MapKit

struct SiteMapView: View {

    let title: String
    let id: String
    let coordinate: CLLocationCoordinate2D
    @State var favourite: Bool
    let onToggleFavourite: (String) -> Void

    @State private var position: MapCameraPosition = .automatic

    var body: some View {
        Map(position: $position) {
            Marker(title, coordinate: coordinate)
        }
        .onAppear{
            let span: MKCoordinateSpan = MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            let region: MKCoordinateRegion = MKCoordinateRegion(center: coordinate, span: span)
            position = .region(region)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading){
                Button{
                    onToggleFavourite(id)
                    favourite.toggle()
                }
                label: {
                    Image(systemName: favourite ? "star.fill" : "star").foregroundStyle(.yellow, .secondary)
                }
            }
            ToolbarItem(placement: .primaryAction) {
                DirectionsMenu(location: CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude), name: title)
            }
        }
    }
}
