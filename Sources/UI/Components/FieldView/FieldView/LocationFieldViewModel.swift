import CoreData
import SwiftUI

final class LocationFieldViewModel: BaseFieldViewModel {
    @Published var address: String = ""
    @Published var isMapPresented = false
    var displayedCoordinates: (lat: Double, lon: Double)?
    let lat: Double
    let lon: Double
    let customFieldDefinition: ValueFetcher<CustomFieldDefinition?>

    private let mapSnapshotService: MapSnapshotService

    init(
        id: UUID,
        title: String,
        lat: Double,
        lon: Double,
        note: Note,
        viewContext: NSManagedObjectContext,
        mapSnapshotService: MapSnapshotService
    ) {
        customFieldDefinition = ValueFetcher<CustomFieldDefinition?>({ () throws(JournalError) in
            try Self.fetchCustomFieldDefinition(viewContext, identifier: CustomFieldDefinition.locationFieldIdentifier)
        })
        self.lat = lat
        self.lon = lon
        self.mapSnapshotService = mapSnapshotService
        super.init(id: id, title: title, note: note, viewContext: viewContext)
    }

    private static func fetchCustomFieldDefinition(_ context: NSManagedObjectContext, identifier: String) throws(JournalError) -> CustomFieldDefinition? {
        let predicate = NSPredicate(format: "%K == %@", #keyPath(CustomFieldDefinition.identifier), identifier)
        let fetchRequest = CustomFieldDefinition.makeDefaultFetchRequest([predicate])
        return try context.journal.fetch(fetchRequest).first
    }

    override func makeCustomActions() throws(JournalError) -> [Action] {
        let variableValues = ["lat": "\(lat)", "lon": "\(lon)"]
        return try makeCustomActions(for: customFieldDefinition, variableValues: variableValues)
    }

    override func makeDefaultAction() -> Action? {
        LocationShowAction(showMap: { [weak self] in
            guard let self else { return }
            displayedCoordinates = (lat, lon)
            isMapPresented = true
        })
    }

    func mapSnapshot(size: CGSize, scale: CGFloat, isDark: Bool) async throws -> UIImage {
        try await mapSnapshotService.leftAlignedMapSnapshot(
            latitude: lat,
            longitude: lon,
            size: size, scale: scale, isDark: isDark
        )
    }

    func loadAddress() async throws {
        let result = try await mapSnapshotService.address(latitude: lat, longitude: lon) ?? ""
        withAnimation(.easeIn(duration: 0.2)) { address = result }
    }
}
