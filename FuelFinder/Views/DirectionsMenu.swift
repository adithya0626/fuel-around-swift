import SwiftUI
import MapKit

struct DirectionsMenu: View {

    let location: CLLocation
    let name: String

    @Environment(\.openURL) var openURL

    var body: some View {
        let latitude = location.coordinate.latitude
        let longitude = location.coordinate.longitude
        Menu {
            Button("Apple Maps") {
                //let item = MKMapItem(location: location, address: address)
                let placemark = MKPlacemark(coordinate: location.coordinate)
                let item = MKMapItem(placemark: placemark)
                item.name = name
                item.openInMaps()
            }
            if (UIApplication.shared.canOpenURL(URL(string:"comgooglemaps://")!)){
                Button ("Google Maps") {
                    openURL(URL(string:"https://www.google.com/maps/dir/?api=1&destination=\(latitude),\(longitude)")!)
                }
            }
            if (UIApplication.shared.canOpenURL(URL(string:"waze://")!)){
                Button ("Waze") {
                    openURL(URL(string:"waze://?ll=\(latitude),\(longitude)&navigate=yes,")!)
                }
            }
        }label: {
           Text("Directions")
        }
    }
}
