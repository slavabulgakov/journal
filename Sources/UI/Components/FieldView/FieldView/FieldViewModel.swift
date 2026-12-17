import CoreData
import SwiftUI

final class FieldViewModel: BaseViewModel, Identifiable {
    @Published var actions = [Action]()
    @Published var isExecutingDefaultAction: Bool = false
    @Published var address: String = ""
    @Published var isMapPresented = false
    var displayedCoordinates: (lat: Double, lon: Double)?
    let id: UUID
    var title: String
    var kind: Kind
    var backgroundColor: Color? { isExecutingDefaultAction ? .accentColor : nil }
    var titleColor: Color { isExecutingDefaultAction ? .white : .secondary }
    var actionsButtonColor: Color { isExecutingDefaultAction ? .white : .secondary }
    var executingActionTitle = ""

    var value: String {
        guard !isEmpty else { return "Empty" }
        switch kind {
        case .text(let text):
            return text
        case .phoneNumber(let phoneNumber, _):
            return phoneNumber
        case .customFieldDefinition(_, _, _, let variableValues):
            let tuples: [(variable: String, value: String)] = variableValues
                .map({ (variable: $0.key, value: $0.value) })
                .sorted(by: { $0.variable.compare($1.variable) == .orderedAscending })
            let hasMultipleVariables = tuples.count > 1
            return tuples.map { variable, value in
                hasMultipleVariables ? "\(variable):\(String.nonBreakingSpace)\(value)" : value
            }
            .joined(separator: ", ")
        case .attachment(let metadata, _):
            return metadata?.fileName ?? ""
        case .location(let lat, let lon, _):
            return "\(lat), \(lon)"
        case .unsupported: return "Unsupported"
        }
    }

    private var location: (lat: Double, lon: Double)? {
        switch kind {
        case .text, .phoneNumber: nil
        case .location(let latitude, let longitude, _):
            if let lat = Double(latitude), let lon = Double(longitude) {
                (lat, lon)
            } else {
                nil
            }
        case .customFieldDefinition(let identifier, _, _, let variableValues) where identifier == "location":
            if let lat = Double(variableValues["lat"] ?? ""), let lon = Double(variableValues["lon"] ?? "") {
                (lat, lon)
            } else {
                nil
            }
        case .attachment: nil
        case .unsupported: nil
        case .customFieldDefinition:
            nil
        }
    }

    var shouldShowMap: Bool { location != nil }

    var isDisabled: Bool {
        switch kind {
        case .text, .phoneNumber, .customFieldDefinition, .attachment, .location: isEmpty
        case .unsupported: true
        }
    }

    private let showFile: (URL) -> Void
    private let note: Note
    private let viewContext: NSManagedObjectContext
    private let mapSnapshotService: MapSnapshotService

    private var isEmpty: Bool {
        switch kind {
        case .text(let text), .phoneNumber(let text, _):
            text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .customFieldDefinition(_, _, _, let values):
            values.values.allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        case .attachment(let attachmentId, _):
            attachmentId == nil
        case .location(let lat, let lon, _):
            lat.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                && lon.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .unsupported:
            false
        }
    }

    init(_ field: Field, note: Note, viewContext: NSManagedObjectContext, mapSnapshotService: MapSnapshotService, showFile: @escaping (URL) -> Void) {
        id = field.id
        title = field.title
        self.showFile = showFile
        self.note = note
        kind = Kind(field.kind, viewContext: viewContext)
        self.viewContext = viewContext
        self.mapSnapshotService = mapSnapshotService
    }

    func loadActions() {
        run { () throws(JournalError) in
            actions = try makeActions()
        }
    }

    private func makeActions() throws(JournalError) -> [Action] {
        var actions = [Action]()
        switch kind {
        case .text, .attachment, .unsupported:
            break
        case .location(let lat, let lon, let customFieldDefinition):
            let variableValues = ["lat": lat, "lon": lon]
            try actions.append(contentsOf: makeCustomActions(for: customFieldDefinition, variableValues: variableValues))
        case .phoneNumber(let phoneNumber, let customFieldDefinition):
            let variableValues = try customFieldDefinition.value?.phoneNumberVariableValues(phoneNumber) ?? [:]
            try actions.append(contentsOf: makeCustomActions(for: customFieldDefinition, variableValues: variableValues))
        case .customFieldDefinition(_, _, let customFieldDefinition, let variableValues):
            try actions.append(contentsOf: makeCustomActions(for: customFieldDefinition, variableValues: variableValues))
        }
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
        let action: Action
        switch kind {
        case .text, .phoneNumber, .customFieldDefinition:
            action = CopyAction(value: value)
        case .location(let lat, let lon, _):
            action = LocationShowAction(showMap: { [weak self] in
                guard let self else { return }
                displayedCoordinates = (Double(lat)!, Double(lon)!)
                isMapPresented = true
            })
        case .attachment(_, let attachment):
            action = AttachmentShowAction(attachment, showFile: showFile)
        case .unsupported:
            return nil
        }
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
