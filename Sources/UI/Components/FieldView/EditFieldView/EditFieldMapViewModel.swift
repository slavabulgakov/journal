import CoreData
import SwiftUI

final class EditFieldMapViewModel: BaseViewModel, Identifiable {
    let viewContext: NSManagedObjectContext
    @Published var lat: String
    @Published var lon: String
    @Published var title: String
    let id: UUID
    private let mapSnapshotService: MapSnapshotService
    private weak var delegate: EditFieldViewModelDelegate?

    init(
        id: UUID,
        title: String,
        lat: String,
        lon: String,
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
        super.init()
    }

    init(
        title: String,
        lat: String,
        lon: String,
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
        super.init()
    }

    func delete() {
        delegate?.deleteField(withID: id)
    }

    var isEmpty: Bool {
        lat.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && lon.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func updateLocation(_ location: CLLocationCoordinate2D) {
        lat = "\(location.latitude)"
        lon = "\(location.longitude)"
    }

    func mapSnapshot(size: CGSize, scale: CGFloat, isDark: Bool) async throws -> UIImage {
        try await mapSnapshotService.snapshotCenteredMap(
            latitude: Double(lat)!,
            longitude: Double(lon)!,
            size: size,
            scale: scale,
            isDark: isDark
        )
    }

    func loadAddress(lat: Double, lon: Double) async throws -> String? {
        try await mapSnapshotService.address(latitude: lat, longitude: lon)
    }
}
