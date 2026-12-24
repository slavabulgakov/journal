import CoreData
import SwiftUI

@MainActor
final class EditLocationFieldViewModel: ObservableObject, Identifiable {
    @Published var location: Location
    @Published var title: String
    let id: UUID
    private let mapSnapshotService: MapSnapshotService
    private weak var delegate: EditFieldViewModelDelegate?

    init(
        id: UUID,
        title: String,
        location: Location,
        mapSnapshotService: MapSnapshotService,
        delegate: EditFieldViewModelDelegate
    ) {
        self.id = id
        self.title = title
        self.location = location
        self.delegate = delegate
        self.mapSnapshotService = mapSnapshotService
    }

    init(
        title: String,
        location: Location,
        mapSnapshotService: MapSnapshotService,
        delegate: EditFieldViewModelDelegate
    ) {
        id = UUID()
        self.title = title
        self.location = location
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
