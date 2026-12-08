import SwiftUI

struct DistanceFilter :  View {

    @Binding var maxDistanceMiles : Double

    var body : some View {
        VStack{
            HStack{
                Text("Max Distance:")
                Spacer()
                Text("\(Int(maxDistanceMiles)) miles")
            }
            Slider(
                value: $maxDistanceMiles,
                in: 1...25,
                step: 1
            )
            Text("Distance limit does not apply when viewing favourites")
                .font(.footnote)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

#Preview {
    @Previewable @State var maxDistanceMiles: Double = 5
    DistanceFilter(maxDistanceMiles: $maxDistanceMiles).padding()
}
