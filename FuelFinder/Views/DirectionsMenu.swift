import SwiftUI
import MapKit

struct DirectionsMenu: View {

    let location: CLLocation
    let name: String

    var body: some View {
        Menu {
            Button("Apple Maps") {
                //let item = MKMapItem(location: location, address: address)
                let placemark = MKPlacemark(coordinate: location.coordinate)
                let item = MKMapItem(placemark: placemark)
                item.name = name
                item.openInMaps()
            }
        }label: {
           Text("Directions")
        }
    }
}
