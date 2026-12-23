import CoreData
import SwiftUI

@MainActor
final class EditLocationFieldViewModel: ObservableObject, Identifiable {
    let viewContext: NSManagedObjectContext
    @Published var lat: Double
    @Published var lon: Double
    @Published var title: String
    let id: UUID
    private let mapSnapshotService: MapSnapshotService
    private weak var delegate: EditFieldViewModelDelegate?
    var coordinate2D: CLLocationCoordinate2D {
        .init(latitude: lat, longitude: lon)
    }

    init(
        id: UUID,
        title: String,
        lat: Double,
        lon: Double,
        viewContext: NSManagedObjectContext,
        mapSnapshotService: MapSnapshotService,
        delegate: EditFieldViewModelDelegate
    ) {
        self.id = id
        self.title = title
        self.lat = lat
        self.lon = lon
        self.delegate = delegate
        self.viewContext = viewContext
        self.mapSnapshotService = mapSnapshotService
    }

    init(
        title: String,
        lat: Double,
        lon: Double,
        viewContext: NSManagedObjectContext,
        mapSnapshotService: MapSnapshotService,
        delegate: EditFieldViewModelDelegate
    ) {
        id = UUID()
        self.title = title
        self.lat = lat
        self.lon = lon
        self.viewContext = viewContext
        self.mapSnapshotService = mapSnapshotService
        self.delegate = delegate
    }

    func delete() {
        delegate?.deleteField(withID: id)
    }

    func updateLocation(_ location: CLLocationCoordinate2D) {
        lat = location.latitude
        lon = location.longitude
    }

    func mapSnapshot(size: CGSize, scale: CGFloat, isDark: Bool) async throws -> UIImage {
        try await mapSnapshotService.snapshot(
            latitude: lat,
            longitude: lon,
            size: size,
            scale: scale,
            isDark: isDark
        )
    }

    func loadAddress(lat: Double, lon: Double) async throws -> String? {
        try await mapSnapshotService.address(latitude: lat, longitude: lon)
    }
}
