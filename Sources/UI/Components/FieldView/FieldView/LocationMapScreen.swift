import SwiftUI
import MapKit

struct LocationPin: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
}

struct LocationMapScreen: View {
    let title: String
    private let coordinate: CLLocationCoordinate2D
    private let pins: [LocationPin]

    @Environment(\.dismiss) private var dismiss
    @State private var region: MKCoordinateRegion

    init(latitude: Double, longitude: Double, title: String) {
        let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        self.coordinate = coordinate
        self.title = title
        self.pins = [LocationPin(coordinate: coordinate)]
        _region = State(initialValue: MKCoordinateRegion(
            center: coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
        ))
    }

    var body: some View {
        NavigationStack {
            Map(coordinateRegion: $region, annotationItems: pins) { pin in
                MapMarker(coordinate: pin.coordinate, tint: .red)
            }
            .ignoresSafeArea(edges: .bottom)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
        }
    }

    private func openInMaps() {
        let item = MKMapItem(placemark: MKPlacemark(coordinate: coordinate))
        item.name = title
        item.openInMaps()
    }
}
