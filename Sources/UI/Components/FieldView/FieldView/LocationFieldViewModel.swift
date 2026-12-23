import CoreData
import SwiftUI

final class LocationFieldViewModel: BaseFieldViewModel {
    @Published var address: String = ""
    @Published var isMapPresented = false
    var displayedCoordinates: (lat: Double, lon: Double)?
    let lat: String
    let lon: String
    let customFieldDefinition: ValueFetcher<CustomFieldDefinition?>

    private var location: (lat: Double, lon: Double)? {
        if let latitude = Double(lat), let longitude = Double(lon) {
            (latitude, longitude)
        } else {
            nil
        }
    }

    var isDisabled: Bool {
        lat.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && lon.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private let mapSnapshotService: MapSnapshotService

    init(id: UUID, title: String, lat: String, lon: String, note: Note, viewContext: NSManagedObjectContext, mapSnapshotService: MapSnapshotService) {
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
        let variableValues = ["lat": lat, "lon": lon]
        return try makeCustomActions(for: customFieldDefinition, variableValues: variableValues)
    }

    override func makeDefaultAction() -> Action? {
        LocationShowAction(showMap: { [weak self] in
            guard let self else { return }
            displayedCoordinates = (Double(lat)!, Double(lon)!)
            isMapPresented = true
        })
    }

    func mapSnapshot(size: CGSize, scale: CGFloat, isDark: Bool) async throws -> UIImage {
        try await mapSnapshotService.leftAlignedMapSnapshot(
            latitude: location!.lat,
            longitude: location!.lon,
            size: size, scale: scale, isDark: isDark
        )
    }

    func loadAddress() async throws {
        let result = try await mapSnapshotService.address(latitude: location!.lat, longitude: location!.lon) ?? ""
        withAnimation(.easeIn(duration: 0.2)) { address = result }
    }
}
