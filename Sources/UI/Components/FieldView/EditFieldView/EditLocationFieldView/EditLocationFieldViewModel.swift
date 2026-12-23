import CoreData
import SwiftUI

@MainActor
final class EditLocationFieldViewModel: ObservableObject, Identifiable {
    let viewContext: NSManagedObjectContext
    @Published var location: Location
    @Published var title: String
    let id: UUID
    private let mapSnapshotService: MapSnapshotService
    private weak var delegate: EditFieldViewModelDelegate?

    init(
        id: UUID,
        title: String,
        location: Location,
        viewContext: NSManagedObjectContext,
        mapSnapshotService: MapSnapshotService,
        delegate: EditFieldViewModelDelegate
    ) {
        self.id = id
        self.title = title
        self.location = location
        self.delegate = delegate
        self.viewContext = viewContext
        self.mapSnapshotService = mapSnapshotService
    }

    init(
        title: String,
        location: Location,
        viewContext: NSManagedObjectContext,
        mapSnapshotService: MapSnapshotService,
        delegate: EditFieldViewModelDelegate
    ) {
        id = UUID()
        self.title = title
        self.location = location
        self.viewContext = viewContext
        self.mapSnapshotService = mapSnapshotService
        self.delegate = delegate
    }

    func delete() {
        delegate?.deleteField(withID: id)
    }

    func mapSnapshot(size: CGSize, scale: CGFloat, isDark: Bool) async throws -> UIImage {
        try await mapSnapshotService.snapshot(
            location: location,
            size: size,
            scale: scale,
            isDark: isDark
        )
    }

    func loadAddress(location: Location) async throws -> String? {
        try await mapSnapshotService.address(location: location)
    }
}
