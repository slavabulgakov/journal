import SwiftUI
import CoreData
import PhotosUI

final class EditFieldViewModel: BaseViewModel, Identifiable {
    let viewContext: NSManagedObjectContext
    @Published var kind: Kind
    @Published var title: String
    let id: UUID
    private weak var delegate: EditFieldViewModelDelegate?

    init(
        field: Field,
        kind: Kind,
        viewContext: NSManagedObjectContext,
        delegate: EditFieldViewModelDelegate
    ) {
        id = field.id
        title = field.title
        self.kind = kind
        self.delegate = delegate
        self.viewContext = viewContext
        super.init()
    }

    init(
        kind: Kind,
        title: String,
        viewContext: NSManagedObjectContext,
        delegate: EditFieldViewModelDelegate
    ) {
        id = UUID()
        self.title = title
        self.kind = kind
        self.viewContext = viewContext
        self.delegate = delegate
        super.init()
    }

    func delete() {
        if case .attachment(let value) = kind, let attachment = value.value {
            attachment.delete(in: viewContext)
        }
        delegate?.delete(self)
    }

    var isEmpty: Bool {
        switch kind {
        case .text(let viewModel), .phoneNumber(let viewModel):
            viewModel.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .customFieldDefinition(let customFieldDefinitionValue):
            customFieldDefinitionValue.values.allSatisfy { $0.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        case .attachment(let attachment):
            attachment.value == nil
        case .location(let lat, let lon):
            lat.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                && lon.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .unsupported:
            false
        }
    }

    func updateLocation(_ location: CLLocationCoordinate2D) {
        kind = .location(
            lat: .init(variable: "lat", value: "\(location.latitude)"),
            lon: .init(variable: "lon", value: "\(location.longitude)")
        )
    }
}
