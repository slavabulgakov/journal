import CoreData
import SwiftUI

final class FieldMapViewModel: BaseViewModel, Identifiable {
    @Published var actions = [Action]()
    @Published var isExecutingDefaultAction: Bool = false
    @Published var address: String = ""
    @Published var isMapPresented = false
    var displayedCoordinates: (lat: Double, lon: Double)?
    let id: UUID
    var title: String
    let lat: String
    let lon: String
    let customFieldDefinition: ValueFetcher<CustomFieldDefinition?>
    var backgroundColor: Color? { isExecutingDefaultAction ? .accentColor : nil }
    var titleColor: Color { isExecutingDefaultAction ? .white : .secondary }
    var actionsButtonColor: Color { isExecutingDefaultAction ? .white : .secondary }
    var executingActionTitle = ""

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

    private let note: Note
    private let viewContext: NSManagedObjectContext
    private let mapSnapshotService: MapSnapshotService

    init(id: UUID, title: String, lat: String, lon: String, note: Note, viewContext: NSManagedObjectContext, mapSnapshotService: MapSnapshotService) {
        self.id = id
        self.title = title
        customFieldDefinition = ValueFetcher<CustomFieldDefinition?>({ () throws(JournalError) in
            try Self.fetchCustomFieldDefinition(viewContext, identifier: "location")
        })
        self.lat = lat
        self.lon = lon
        self.note = note
        self.viewContext = viewContext
        self.mapSnapshotService = mapSnapshotService
    }

    private static func fetchCustomFieldDefinition(_ context: NSManagedObjectContext, identifier: String) throws(JournalError) -> CustomFieldDefinition? {
        let predicate = NSPredicate(format: "%K == %@", #keyPath(CustomFieldDefinition.identifier), identifier)
        let fetchRequest = CustomFieldDefinition.makeDefaultFetchRequest([predicate])
        return try context.journal.fetch(fetchRequest).first
    }

    func loadActions() {
        run { () throws(JournalError) in
            actions = try makeActions()
        }
    }

    private func makeActions() throws(JournalError) -> [Action] {
        let variableValues = ["lat": lat, "lon": lon]
        var actions: [Action] = try makeCustomActions(for: customFieldDefinition, variableValues: variableValues)
        if let action = makeDefaultAction() {
            actions.append(action)
        }
        return actions
    }

    private func makeCustomActions(
        for customFieldDefinition: ValueFetcher<CustomFieldDefinition?>,
        variableValues: [String : String]
    ) throws (JournalError) -> [CustomAction] {
        try customFieldDefinition.value?.actions.map({ action in
            CustomAction(action, variableValues: variableValues)
        }) ?? []
    }

    func execute(_ action: any Action) {
        Task {
            await run { () throws(JournalError) in
                try await action.execute()
                try saveRecentAction(action)
            }
        }
    }

    func executeDefaultAction() {
        if let action = makeDefaultAction() {
            execute(action)
        }
    }

    private func makeDefaultAction() -> Action? {
        let action: Action = LocationShowAction(showMap: { [weak self] in
            guard let self else { return }
            displayedCoordinates = (Double(lat)!, Double(lon)!)
            isMapPresented = true
        })
        return DecoratorAction(action: action) { [weak self] in
            self?.prepareForDefaultActionExecution(for: action)
        }
    }

    private func prepareForDefaultActionExecution(for action: Action) {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        executingActionTitle = action.executingTitle
        isExecutingDefaultAction = true
        Task {
            do {
                try await Task.sleep(nanoseconds: NSEC_PER_SEC)
            } catch {}
            isExecutingDefaultAction = false
        }
    }

    private func saveRecentAction(_ action: Action) throws(JournalError) {
        guard let customAction = action as? CustomAction else { return }
        let payload = try customAction.makeURL()
        RecentAction.saveNew(
            into: viewContext,
            title: customAction.title,
            payload: payload,
            note: note,
            noteTitle: note.title
        )
    }

    func mapSnapshot(size: CGSize, scale: CGFloat, isDark: Bool) async throws -> UIImage {
        try await mapSnapshotService.snapshot(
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
