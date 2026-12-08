import SwiftUI

struct FilterView :  View {

    @Binding var maxDistanceMiles: Double
    @Binding var sortByPrice: Bool

    var body : some View {
        Form {
            Section{
                DistanceFilter(maxDistanceMiles: $maxDistanceMiles)
            }
            Picker(selection: $sortByPrice, label: Text("Sort by")) {
                Text("Price").tag(true)
                Text("Distance").tag(false)
            }
        }
    }
}

#Preview {
    @Previewable @State var maxDistanceMiles: Double = 5
    @Previewable @State var sortByPrice: Bool = false

    FilterView(
        maxDistanceMiles: $maxDistanceMiles,
        sortByPrice: $sortByPrice
    )
}
